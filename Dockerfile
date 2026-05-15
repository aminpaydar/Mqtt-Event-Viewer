FROM nats:2.10-alpine

# Copy NATS configuration
COPY nats.conf /etc/nats/nats.conf

# Expose ports
# 4222: NATS client connections
# 6222: NATS cluster routing (optional)
# 8222: HTTP monitoring
# 1883: MQTT client connections (TCP)
# 9222: WebSocket connections (for browsers)
EXPOSE 4222 6222 8222 1883 9222

# Run NATS with configuration file
ENTRYPOINT ["nats-server"]
CMD ["--config", "/etc/nats/nats.conf"]

