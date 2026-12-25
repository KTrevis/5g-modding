import { studio, verify } from "./studio.mjs";
const { p, b } = await studio();
try {
  await verify(p);
  await p.getByRole("menuitem", { name: "Contenus", exact: true }).click();
  await p.getByRole("tab", { name: "Shorts", exact: true }).click();
  await p
    .getByText("What if Kanto got a Gen 5 remake?", { exact: true })
    .first()
    .waitFor({ timeout: 8000 });
  console.log(
    (await p.locator("body").innerText())
      .split("\n")
      .filter((l) => l.length < 100)
      .slice(-75)
      .join("\n"),
  );
} finally {
  await b.close();
}
