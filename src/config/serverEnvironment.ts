import { z } from 'zod';

const serverEnvironmentSchema = z.object({
  APP_ENV: z.enum(['development', 'test', 'production']).default('development'),
});

export type ServerEnvironment = z.infer<typeof serverEnvironmentSchema>;

/** Server-only configuration. Do not import this module from frontend code. */
export function getServerEnvironment(
  source: NodeJS.ProcessEnv = process.env,
): ServerEnvironment {
  const result = serverEnvironmentSchema.safeParse(source);

  if (!result.success) {
    const fields = result.error.issues.map((issue) => issue.path.join('.')).join(', ');
    throw new Error(`Invalid server environment configuration: ${fields}`);
  }

  return result.data;
}
