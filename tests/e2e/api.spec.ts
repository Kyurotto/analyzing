import { expect, test } from '@playwright/test';

const api = process.env.API_BASE_URL ?? 'http://127.0.0.1:8000';

test.skip(!process.env.API_BASE_URL, 'Set API_BASE_URL to run backend API checks');

test('health endpoint responds', async ({ request }) => {
  const response = await request.get(`${api}/api/health`);
  expect(response.ok()).toBeTruthy();
  expect((await response.json()).status).toBe('ok');
});

test('protected history rejects unauthenticated requests', async ({ request }) => {
  const response = await request.get(`${api}/api/history`);
  expect(response.status()).toBe(401);
});
