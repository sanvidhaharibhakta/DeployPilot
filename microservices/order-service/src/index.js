const express = require('express');
const app = express();
const PORT = process.env.PORT || 3002;

app.use(express.json());

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'order-service',
    timestamp: new Date().toISOString()
  });
});

app.get('/api/orders', (req, res) => {
  res.json([
    { id: 101, userId: 1, product: 'Laptop', amount: 999.99, status: 'shipped' },
    { id: 102, userId: 2, product: 'Keyboard', amount: 79.99, status: 'processing' }
  ]);
});

app.get('/api/orders/:id', (req, res) => {
  const orderId = parseInt(req.params.id);
  const orders = [
    { id: 101, userId: 1, product: 'Laptop', amount: 999.99, status: 'shipped' },
    { id: 102, userId: 2, product: 'Keyboard', amount: 79.99, status: 'processing' }
  ];
  const order = orders.find(o => o.id === orderId);

  if (order) {
    res.json(order);
  } else {
    res.status(404).json({ error: 'Order not found' });
  }
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Order Service running on port ${PORT}`);
  });
}

module.exports = app;