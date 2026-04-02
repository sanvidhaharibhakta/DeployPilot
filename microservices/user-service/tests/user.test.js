const request = require('supertest');
const app = require('../src/index');

describe('User Service', () => {

  test('GET /health should return healthy status', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
    expect(response.body.status).toBe('healthy');
    expect(response.body.service).toBe('user-service');
  });

  test('GET /api/users should return list of users', async () => {
    const response = await request(app).get('/api/users');
    expect(response.status).toBe(200);
    expect(response.body.length).toBeGreaterThan(0);
    expect(response.body[0]).toHaveProperty('name');
    expect(response.body[0]).toHaveProperty('email');
  });

  test('GET /api/users/1 should return a single user', async () => {
    const response = await request(app).get('/api/users/1');
    expect(response.status).toBe(200);
    expect(response.body.name).toBe('Alice Johnson');
  });

  test('GET /api/users/999 should return 404', async () => {
    const response = await request(app).get('/api/users/999');
    expect(response.status).toBe(404);
  });
});