import { test, expect } from "@playwright/test"
import { signIn } from "../support/helpers.mjs"

test.describe("Assignments from a parent", () => {
  test("a parent gives an exercise every day, and the child opens it from „Днес“", async ({ page }) => {
    await signIn(page, "assign-parent@e2e.test")

    await page.locator(".child-card").first().click()
    await page.waitForURL(/\/parents\/children\/\d+/)
    await page.locator("#action-special").click()
    await page.waitForURL(/assignments\/new/)

    // The weekday chips belong to „Избрани дни" only — folded away by CSS
    // when another schedule is picked, with no script.
    const monday = page.getByRole("group", { name: "Дни от седмицата" })
    await expect(monday).toBeVisible()
    await page.locator(".goal-option", { hasText: "Всеки ден" }).click()
    await expect(monday).toBeHidden()

    await page.getByLabel(/Събиране с преминаване/).check()
    await page.locator(".goal-option", { hasText: /^5$/ }).click()
    await page.getByRole("button", { name: "Задай" }).click()

    await page.waitForURL(/\/assignments\/\d+$/)
    await expect(page.getByRole("heading", { name: "Събиране с преминаване" })).toBeVisible()
    await expect(page.getByText("По дни")).toBeVisible()

    await page.getByRole("link", { name: "Рада", exact: true }).click()
    await page.waitForURL(/\/parents\/children\/\d+$/)
    await expect(page.locator("#running").getByText("Събиране с преминаване")).toBeVisible()
    await page.getByRole("button", { name: /^Влез в профила на/ }).click()
    await page.waitForURL(/home/)

    const card = page.locator("[id^=parent-assignment-]")
    await expect(card.getByText("Росица иска")).toBeVisible()
    await expect(card.getByText("5 задачи: Събиране с преминаване")).toBeVisible()
    await card.getByRole("button", { name: "Започни" }).click()
    await page.waitForURL(/\/questions\/\d+/)
    await expect(page.getByText("1 от 5")).toBeVisible()
  })

  // „Задачи за днес“ on a phone: the child's page is the four actions, and
  // the short form is an exercise, a count and today.
  test("a parent gives today's problems in two taps on a phone", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 })
    await signIn(page, "assign-parent@e2e.test")
    await page.screenshot({ path: "tmp/e2e/shots/family.png", fullPage: true })

    await page.locator(".child-card").first().click()
    await page.waitForURL(/\/parents\/children\/\d+$/)
    await page.screenshot({ path: "tmp/e2e/shots/child.png", fullPage: true })
    let scrollWidth = await page.evaluate(() => document.documentElement.scrollWidth)
    expect(scrollWidth).toBeLessThanOrEqual(390)

    await page.locator("#action-quick").click()
    await page.waitForURL(/quick=1/)
    await expect(page.getByLabel(/Събиране с преминаване/)).toBeChecked()
    await page.screenshot({ path: "tmp/e2e/shots/quick.png", fullPage: true })
    scrollWidth = await page.evaluate(() => document.documentElement.scrollWidth)
    expect(scrollWidth).toBeLessThanOrEqual(390)

    await page.getByRole("button", { name: "Задай" }).click()
    await page.waitForURL(/\/parents\/children\/\d+$/)
    await expect(page.getByText(/ще види задачите на „Днес“/)).toBeVisible()
    await expect(page.locator("#running").getByText("Еднократно").first()).toBeVisible()
  })
})
