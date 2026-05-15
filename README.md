# MQTT Event Viewer
![MQTT Event Viewer](./docs/test.png)

# NATS with MQTT Support

A minimal NATS server setup with MQTT client connection support. JetStream is disabled - this uses NATS Core only.

## Ports

| Port | Protocol | Description |
|------|----------|-------------|
| 4222 | NATS | Native NATS client connections |
| 1883 | MQTT | MQTT client connections |
| 8222 | HTTP | Monitoring and health checks |

## Quick Start

### Using Docker Compose

```bash
docker compose up -d
```

## Testing Connections

### Test NATS connection

```bash
# Install nats CLI if needed
# https://github.com/nats-io/natscli

nats pub test.subject "Hello NATS"
nats sub test.subject
```

### Test MQTT connection

```bash
# Using mosquitto client
mosquitto_sub -h localhost -p 1883 -t "test/topic" &
mosquitto_pub -h localhost -p 1883 -t "test/topic" -m "Hello MQTT"
```

### Check server health

```bash
curl http://localhost:8222/healthz
curl http://localhost:8222/varz
```

### Test using viewer
```
google-chrome ./web/index.html
```

```
nats pub user.1 "Hello NATS"
```
You must see new event on the viewer.


## Configuration

The NATS configuration is in `nats.conf`. Key settings:

- **JetStream**: Disabled (`jetstream: off`)
- **MQTT**: Enabled on port 1883
- **Monitoring**: HTTP on port 8222

### MQTT Topic to NATS Subject Mapping

MQTT topics are automatically mapped to NATS subjects:
- MQTT `/` becomes NATS `.`
- Example: `home/sensors/temp` → `home.sensors.temp`

### Limitations without JetStream

- No message persistence
- QoS 1/2 messages work but without durability guarantees
- No retained messages persistence across restarts
- Best suited for real-time messaging scenarios

## Logs

```bash
docker compose logs -f nats
```

