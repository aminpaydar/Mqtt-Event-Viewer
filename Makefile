.PHONY: build up down restart logs logs-follow status health clean test-mqtt test-nats

# Build the Docker image
build:
	docker compose build

# Build without cache
build-fresh:
	docker compose build --no-cache

# Start the server
up:
	docker compose up -d

# Stop the server
down:
	docker compose down

# Restart the server
restart:
	docker compose down && docker compose up -d

# Rebuild and restart
rebuild:
	docker compose down && docker compose build --no-cache && docker compose up -d

# Show logs
logs:
	docker logs nats-mqtt-server

# Follow logs
logs-follow:
	docker compose logs -f nats

# Show container status
status:
	docker compose ps

# Health check
health:
	@curl -s http://localhost:8222/healthz && echo " - NATS is healthy" || echo "NATS is not responding"

# Show server info
info:
	@curl -s http://localhost:8222/varz | jq . 2>/dev/null || curl -s http://localhost:8222/varz

# Show JetStream info
jsinfo:
	@curl -s http://localhost:8222/jsz | jq . 2>/dev/null || curl -s http://localhost:8222/jsz

# Show connections
connz:
	@curl -s http://localhost:8222/connz | jq . 2>/dev/null || curl -s http://localhost:8222/connz

# Test MQTT connection (requires mosquitto-clients)
test-mqtt:
	@echo "Testing MQTT connection..."
	@mosquitto_pub -h localhost -p 1883 -t "test/topic" -m "Hello MQTT" && echo "MQTT publish: OK" || echo "MQTT publish: FAILED"

# Test NATS connection (requires nats CLI)
test-nats:
	@echo "Testing NATS connection..."
	@nats server ping && echo "NATS ping: OK" || echo "NATS ping: FAILED"

# Remove all containers and images
clean:
	docker compose down --rmi all --volumes

# Shell into the container
shell:
	docker exec -it nats-mqtt-server sh

# Serve the web client
serve-web:
	@echo "Serving web client at http://localhost:8080"
	@cd web && python3 -m http.server 8080

# Help
help:
	@echo "Available commands:"
	@echo "  make build        - Build the Docker image"
	@echo "  make build-fresh  - Build without cache"
	@echo "  make up           - Start the server"
	@echo "  make down         - Stop the server"
	@echo "  make restart      - Restart the server"
	@echo "  make rebuild      - Rebuild and restart"
	@echo "  make logs         - Show logs"
	@echo "  make logs-follow  - Follow logs"
	@echo "  make status       - Show container status"
	@echo "  make health       - Health check"
	@echo "  make info         - Show server info"
	@echo "  make jsinfo       - Show JetStream info"
	@echo "  make connz        - Show connections"
	@echo "  make test-mqtt    - Test MQTT connection"
	@echo "  make test-nats    - Test NATS connection"
	@echo "  make clean        - Remove containers and images"
	@echo "  make shell        - Shell into container"
	@echo "  make serve-web    - Serve web client on port 8080"

