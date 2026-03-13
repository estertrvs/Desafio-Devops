const express = require('express');
const app = express();
const port = process.env.PORT || 8080;

app.use(express.json());

app.get('/health', (req, res) => res.json({ status: 'ok' }));

app.get('/api/moment', (req, res) => {
  res.json({ message: 'Hello from Momentos backend', timestamp: new Date().toISOString() });
});

app.post('/api/echo', (req, res) => {
  res.json({ received: req.body, timestamp: new Date().toISOString() });
});

app.listen(port, () => {
  console.log(`Momentos backend listening on ${port}`);
});
