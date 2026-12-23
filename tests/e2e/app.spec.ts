import { expect, test, type Page } from '@playwright/test';

// Flutter web sometimes drops fill() on mobile viewports; type like a user.
async function signIn(page: Page) {
  await page.goto('/');
  await page.getByRole('button', { name: 'Sign in' }).waitFor({ timeout: 30000 });
  await page.getByLabel('Email').click();
  await page.getByLabel('Email').pressSequentially('user@example.com');
  await page.getByLabel('Password').click();
  await page.getByLabel('Password').pressSequentially('password123');
  await page.getByRole('button', { name: 'Sign in' }).click();
  await expect(page.getByText('Hello, user')).toBeVisible({ timeout: 30000 });
}

test('login, scan logo, and see result', async ({ page }) => {
  await signIn(page);
  await page.getByText('Logo scanner').click();

  await expect(page.getByText('Scan a brand logo')).toBeVisible();
  await page.getByRole('button', { name: 'Open logo camera' }).click();
  await page.getByRole('button', { name: 'Use sample logo' }).click();
  await page.getByRole('button', { name: 'Analyze logo' }).click();

  await expect(page.getByText('Logo assessment')).toBeVisible({ timeout: 30000 });
  await expect(page.getByText('Potentially Original')).toBeVisible();
});

test('product scan compares seller price', async ({ page }) => {
  await signIn(page);
  await page.getByText('Product scanner').click();

  await expect(page.getByText('Scan the whole product')).toBeVisible();
  await page.getByRole('button', { name: 'Open product camera' }).click();
  await page.getByRole('button', { name: 'Use sample product' }).click();
  await page.getByRole('button', { name: 'Analyze product' }).click();

  await expect(page.getByText('Product assessment')).toBeVisible({ timeout: 30000 });
  await page.getByRole('button', { name: 'Compare seller price' }).click();
  await expect(page.getByText('Reference prices are estimates.', { exact: false })).toBeVisible();
  const priceField = page.getByRole('textbox').first();
  await priceField.click();
  await priceField.pressSequentially('7000');
  await page.getByRole('button', { name: 'Compare price' }).click();
  // Flutter web exposes the result through semantics labels, not DOM text.
  await expect(page.locator('[aria-label*="Result: Above Reference"]').first()).toBeAttached();
});

test('home layout has no horizontal overflow', async ({ page }) => {
  await signIn(page);

  const overflow = await page.evaluate(
    () => document.documentElement.scrollWidth > window.innerWidth + 2,
  );
  expect(overflow).toBe(false);
});

test('admin dashboard route loads and fits the viewport', async ({ page }) => {
  await page.goto('/#/admin');
  await expect(page.getByRole('button', { name: 'Sign in' })).toBeVisible({ timeout: 30000 });
  await expect(page.getByRole('textbox', { name: 'Email' })).toBeVisible();

  const overflow = await page.evaluate(
    () => document.documentElement.scrollWidth > window.innerWidth + 2,
  );
  expect(overflow).toBe(false);
});
