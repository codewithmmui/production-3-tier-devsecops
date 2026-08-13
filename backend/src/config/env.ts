import 'dotenv/config';
import { z } from 'zod';
const schema=z.object({NODE_ENV:z.enum(['development','test','production']).default('development'),PORT:z.coerce.number().int().positive().default(3000),DB_HOST:z.string().default('postgres'),DB_PORT:z.coerce.number().int().positive().default(5432),DB_NAME:z.string().default('taskdb'),DB_USER:z.string().default('taskuser'),DB_PASSWORD:z.string().min(1).default('change-me'),DB_SSL:z.enum(['true','false']).default('false'),CORS_ORIGIN:z.string().default('http://localhost:8080'),LOG_LEVEL:z.enum(['fatal','error','warn','info','debug','trace','silent']).default('info')});
const parsed=schema.safeParse(process.env); if(!parsed.success){throw new Error(`Invalid environment: ${parsed.error.issues.map(i=>i.path.join('.')+': '+i.message).join(', ')}`)}
export const env=parsed.data;
