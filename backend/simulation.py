import random
import math
from dataclasses import dataclass, field, asdict
from datetime import datetime, timezone


THRESHOLDS = {
    "rpm":         {"min": 5.0,  "max": 25.0},
    "temperature": {"min": 10.0, "max": 70.0},
    "vibration":   {"min": 0.0,  "max": 4.5},
    "wind_speed":  {"min": 2.0,  "max": 25.0},
}

CRITICAL_THRESHOLDS = {
    "rpm":         28.0,
    "temperature": 82.0,
    "vibration":   5.0,
    "wind_speed":  20.0,
}


@dataclass
class SensorReading:
    timestamp:    str
    rpm:          float
    temperature:  float
    vibration:    float
    wind_speed:   float
    power_output: float
    alerts:       list[str]
    status:       str

    def to_dict(self) -> dict:
        return asdict(self)

    @property
    def primary_alert(self) -> str:
        return self.alerts[0] if self.alerts else "none"


class TurbineSimulator:

    def __init__(self):
        self._sensor_config: dict[str, tuple] = {
            "rpm":         (15.0, 0.43,  3.0,  30.0),
            "temperature": (45.0, 0.6,  5.0,  90.0),
            "vibration":   (1.5,  0.09, 0.0,  6.0),
            "wind_speed":  (12.0, 0.4,  0.0,  30.0),
        }

        for name, (initial, *_) in self._sensor_config.items():
            setattr(self, name, initial)

        self._fault_timer:  int        = 0
        self._active_fault: str | None = None
        self._history:      list[dict] = []
        self._max_history:  int        = 100

    def _random_walk(self, value, step, min_val, max_val) -> float:
        # Mean reversion — 2% pull toward midpoint every tick.
        # Keeps values from permanently drifting to extremes
        # after a fault clears.
        midpoint  = (min_val + max_val) / 2.0
        reversion = (midpoint - value) * 0.02

        delta     = random.uniform(-step, step) + reversion
        new_value = value + delta

        # Boundary bounce — reflect off hard limits
        if new_value < min_val:
            new_value = min_val + abs(delta)
        elif new_value > max_val:
            new_value = max_val - abs(delta)

        return round(new_value, 2)

    def _inject_fault(self) -> None:
        self._fault_timer += 1

        # Only mechanical sensors — wind speed is external, not a fault
        faultable_sensors = ["rpm", "temperature", "vibration"]

        if self._fault_timer > 60 and self._active_fault is None:
            self._active_fault = random.choice(faultable_sensors)
            self._fault_timer  = 0

        if self._fault_timer > 20 and self._active_fault is not None:
            self._active_fault = None
            self._fault_timer  = 0

        if self._active_fault is not None:
            current           = getattr(self, self._active_fault)
            _, _, _, hard_max = self._sensor_config[self._active_fault]
            pushed            = min(current + self._fault_push(self._active_fault), hard_max)
            setattr(self, self._active_fault, round(pushed, 2))

    def _fault_push(self, sensor: str) -> float:
        return {
            "rpm":         0.8,
            "temperature": 1.2,
            "vibration":   0.15,
        }.get(sensor, 0.5)

    def _determine_alerts(self) -> list[str]:
        alerts = []
        for sensor, bounds in THRESHOLDS.items():
            value = getattr(self, sensor)
            if value < bounds["min"] or value > bounds["max"]:
                alerts.append(sensor)
        return alerts

    def _determine_status(self, alerts: list[str]) -> str:
        if not alerts:
            return "normal"
        for sensor in alerts:
            value    = getattr(self, sensor)
            critical = CRITICAL_THRESHOLDS.get(sensor, float("inf"))
            if value > critical:
                return "critical"
        return "warning"

    def _power_from_wind(self, wind_speed: float) -> float:
        if wind_speed < 3.0 or wind_speed > 25.0:
            return 0.0
        t = (wind_speed - 3.0) / (12.0 - 3.0)
        return round(2.0 * (t ** 3), 3)

    def tick(self) -> SensorReading:
        for name, (_, step, hard_min, hard_max) in self._sensor_config.items():
            current = getattr(self, name)
            setattr(self, name, self._random_walk(current, step, hard_min, hard_max))

        self._inject_fault()

        alerts = self._determine_alerts()
        status = self._determine_status(alerts)
        power  = self._power_from_wind(self.wind_speed)

        reading = SensorReading(
            timestamp    = datetime.now(timezone.utc).isoformat(),
            rpm          = self.rpm,
            temperature  = self.temperature,
            vibration    = self.vibration,
            wind_speed   = self.wind_speed,
            power_output = power,
            alerts       = alerts,
            status       = status,
        )

        self._history.append(reading.to_dict())
        if len(self._history) > self._max_history:
            self._history.pop(0)

        return reading

    def get_history(self) -> list[dict]:
        return list(self._history)