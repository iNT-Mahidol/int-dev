import { fileURLToPath } from "node:url";
import { defineConfig } from "vitest/config";

export default defineConfig({
  resolve: {
    alias: {
      "@": fileURLToPath(new URL("./src", import.meta.url)),
      "server-only": fileURLToPath(new URL("./src/test-utils/server-only.ts", import.meta.url)),
    },
  },
  test: { include: ["src/**/*.db.test.ts"], fileParallelism: false },
});
