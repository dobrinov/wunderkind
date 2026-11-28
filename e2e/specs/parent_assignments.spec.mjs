import { test, expect } from "@playwright/test"
import { signIn } from "../support/helpers.mjs"

test.describe("Assignments from a parent", () => {
  test("a parent gives an exercise every day, and the child opens it from „Днес“", async ({ page }) => {
    await signIn(page, "assign-parent@e2e.test")

    await page.getByRole("link", { name: "Виж напредъка" }).first().click()
    await page.waitForURL(/\/parents\/children\/\d+/)
    await page.locator(".segmented").getByRole("link", { name: "Какво упражнява" }).click()
    await page.waitForURL(/tab=practice/)
    await expect(page.getByText("Задачи от теб")).toBeVisible()

    await page.getByRole("link", { name: "Нова задача" }).click()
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

    await page.getByRole("link", { name: "Рада" }).first().click()
    await page.waitForURL(/tab=practice/)
    await page.getByRole("button", { name: "Влез в профила" }).click()
    await page.waitForURL(/home/)

    const card = page.locator("[id^=parent-assignment-]")
    await expect(card.getByText("Росица иска")).toBeVisible()
    await expect(card.getByText("5 задачи: Събиране с преминаване")).toBeVisible()
    await card.getByRole("button", { name: "Започни" }).click()
    await page.waitForURL(/\/questions\/\d+/)
    await expect(page.getByText("1 от 5")).toBeVisible()
  })
})
