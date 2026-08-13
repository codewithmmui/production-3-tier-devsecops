import { pino } from 'pino'; import { env } from '../config/env.js';
export const logger=pino({level:env.LOG_LEVEL,base:{service:'task-api',environment:env.NODE_ENV},redact:{paths:['req.headers.authorization','password','DB_PASSWORD','apiKey','token'],censor:'[REDACTED]'},timestamp:pino.stdTimeFunctions.isoTime});
