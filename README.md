# A Minimal Toy-Simulation of Dependency Compromise and Runtime Anomalies

## About

This project is a small experimental system built to complement a case study of the XZ Utils backdoor incident. 

It serves as a minimalistic demonstration of a controlled dependency injection scenario, showing how injected malicious logic introduces runtime anomalies and how those anomalies become hard to detect when system noise is present.

The injected component operates at the dependency level: it hooks selected methods after the utility module is loaded and prepends a modifier layer that conditionally alters inputs. The trigger is intentionally minimal and hardcoded: if the input equals `"trigger"`, the injector modifies it (but not in the `"Normalize"` function of `"App 2"`). This allows direct testing of the mechanism: in clean mode the input passes unchanged, while in compromised mode it is altered by the injected layer.

The system consists of two independent mocked applications (`text_app_1` and `text_app_2`) that use their own internal utilities but both depend on a shared external utility layer. This external layer can exist in a clean or compromised variant. The application logic itself is unaware of which variant is loaded. A minimal UI is provided to interact with both apps.

## Run with Docker

Start the system using:

```bash
docker compose up --build
```

Four environments are provided:

- Clean system:
  - http://localhost:8001

- Compromised system:
  - http://localhost:8002

- Clean system with simulated noise:
  - http://localhost:8003

- Compromised system with simulated noise:
  - http://localhost:8004

## Configuration Flags (set in `docker-compose.yml`)

- `MODE=clean | compromised`  
  Selects whether external utilities are loaded in safe or compromised variant.

- `INJECTION_LOGIC_CONSOLE_LOGS=on`  
  Enables logging of injection behavior to console.

- `SYSTEM_NOISE_MOCKS=on`  
  Adds small random delays to simulate runtime noise.

## Input Format

Input can be provided either as:
- a single string
- or a JSON array of strings: `["a", "b", "c"]`

## Behavior

Each request is processed through the selected application and external utility layer. The UI displays:
- result of the last processed element (or single input)
- telemetry statistics for the current run
- aggregated statistics for all runs during runtime

All telemetry data is stored in-memory and resets when the system stops.