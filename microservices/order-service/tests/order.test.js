const request = require('supertest');
const app = require('../src/index');

describe('Order Service', () => {

  test('GET /health should return healthy status', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
    expect(response.body.status).toBe('healthy');
    expect(response.body.service).toBe('order-service');
  });

  test('GET /api/orders should return list of orders', async () => {
    const response = await request(app).get('/api/orders');
    expect(response.status).toBe(200);
    expect(response.body.length).toBeGreaterThan(0);
    expect(response.body[0]).toHaveProperty('product');
    expect(response.body[0]).toHaveProperty('amount');
  });

  test('GET /api/orders/101 should return a single order', async () => {
    const response = await request(app).get('/api/orders/101');
    expect(response.status).toBe(200);
    expect(response.body.product).toBe('Laptop');
  });

  test('GET /api/orders/999 should return 404', async () => {
    const response = await request(app).get('/api/orders/999');
    expect(response.status).toBe(404);
  });
});