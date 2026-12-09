import type { z } from "zod";
import { err } from "./result";

export function validationError(error: z.ZodError) {
  const fieldErrors: Record<string, string[]> = {};
  for (const issue of error.issues) (fieldErrors[issue.path.join(".")] ??= []).push(issue.message);
  return { ...err("VALIDATION"), fieldErrors };
}
