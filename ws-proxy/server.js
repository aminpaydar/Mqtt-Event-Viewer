const net = require('net');
const { WebSocketServer } = require('ws');

const WS_PORT = 9001;
const MQTT_HOST = 'nats';
const MQTT_PORT = 1883;

const wss = new WebSocketServer({ 
  port: WS_PORT,
  perMessageDeflate: false
});

console.log(`MQTT WebSocket proxy listening on port ${WS_PORT}`);
console.log(`Proxying to ${MQTT_HOST}:${MQTT_PORT}`);

wss.on('connection', (ws, req) => {
  console.log(`New WebSocket connection from ${req.socket.remoteAddress}`);

  const tcpSocket = net.createConnection({
    host: MQTT_HOST,
    port: MQTT_PORT
  });

  tcpSocket.on('connect', () => {
    console.log('Connected to MQTT broker');
  });

  tcpSocket.on('data', (data) => {
    if (ws.readyState === ws.OPEN) {
      ws.send(data);
    }
  });

  tcpSocket.on('error', (err) => {
    console.error('TCP socket error:', err.message);
    ws.close();
  });

  tcpSocket.on('close', () => {
    console.log('TCP connection closed');
    ws.close();
  });

  ws.on('message', (data) => {
    if (tcpSocket.writable) {
      tcpSocket.write(data);
    }
  });

  ws.on('close', () => {
    console.log('WebSocket connection closed');
    tcpSocket.destroy();
  });

  ws.on('error', (err) => {
    console.error('WebSocket error:', err.message);
    tcpSocket.destroy();
  });
});

wss.on('error', (err) => {
  console.error('WebSocket server error:', err);
});

