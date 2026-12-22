import { test, expect } from './agents/fixtures/construct';

// Seed for the Playwright agents: opens Crestron Construct (Electron) at its start page.
test.describe('Crestron Construct', () => {
  test('seed', async ({ page }) => {
    await expect(page.locator('#OpenExistingSolution')).toBeVisible();
  });
});
