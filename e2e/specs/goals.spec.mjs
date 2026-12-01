import { test, expect } from "@playwright/test"
import { signIn } from "../support/helpers.mjs"

test.describe("Goals and rewards", () => {
  test("a parent sets a goal of several conditions and the child sees it in the parent's own words", async ({ page }) => {
    await signIn(page, "parent@e2e.test")

    await page.locator(".child-card").first().click()
    await page.waitForURL(/\/parents\/children\/\d+/)
    // The child's page opens on the four actions, with the running goal under them.
    await expect(page.locator("#running").getByText("Сладолед в събота")).toBeVisible()

    await page.locator("#action-goal").click()

    // The suggested goal: minutes on four days and seven answers in ten. The
    // card under the form is redrawn by the server in the child's own words.
    const preview = page.locator("#goal_preview")
    await expect(preview).toContainText("поне 70% верни")
    await expect(preview).toContainText(/поне \d+ минути тренировка на ден, 4 дни/)

    await page.locator("#goal_accuracy_on").uncheck()
    await expect(preview).not.toContainText("верни")
    await page.locator("#goal_total_on").check()
    await page.getByRole("spinbutton", { name: "Общо задачи" }).fill("60")
    await expect(preview).toContainText("общо 60 решени задачи")

    // The days row belongs to the per-day conditions and folds away without them.
    await page.locator("#goal_minutes_on").uncheck()
    await expect(page.getByRole("spinbutton", { name: "В колко дни" })).toBeHidden()
    await page.locator("#goal_minutes_on").check()

    await page.getByRole("textbox", { name: "Награда" }).fill("Разходка до зоопарка")
    await expect(preview).toContainText("Разходка до зоопарка")
    await page.locator(".goal-theme", { hasText: "Ракета" }).click()
    await page.getByRole("button", { name: "Обещай" }).click()

    await page.waitForURL(/\/parents\/children\/\d+$/)
    await expect(page.locator("#running").getByText("Разходка до зоопарка")).toBeVisible()
    await page.getByRole("link", { name: "Всички цели и награди" }).click()
    await expect(page.getByText(/общо 60 решени задачи/)).toBeVisible()

    // The child reads it on their own home page, verbatim.
    await page.getByRole("link", { name: "Ния", exact: true }).click()
    await page.getByRole("button", { name: /^Влез в профила на/ }).click()
    await page.waitForURL(/home/)
    await expect(page.getByText("Цели и награди")).toBeVisible()
    await expect(page.getByText("Разходка до зоопарка")).toBeVisible()
  })

  test("a won goal is celebrated once, full screen, in its theme", async ({ page }) => {
    await signIn(page, "celebrate-parent@e2e.test")
    await page.locator(".child-card").first().click()
    await page.waitForURL(/\/parents\/children\/\d+/)
    await page.getByRole("button", { name: /^Влез в профила на/ }).click()
    await page.waitForURL(/home/)

    const celebration = page.getByRole("dialog", { name: "Към звездите, Лора!" })
    await expect(celebration).toBeVisible()
    await expect(celebration).toContainText("Кино в неделя")
    await expect(celebration).toContainText("Деница обеща")
    await celebration.getByRole("button", { name: "Страхотно!" }).click()
    await expect(celebration).toBeHidden()

    await page.reload()
    await expect(page.getByText("Кино в неделя").first()).toBeVisible()
    await expect(page.getByRole("dialog", { name: "Към звездите, Лора!" })).toHaveCount(0)
  })
})
