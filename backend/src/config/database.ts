import pg from 'pg'; import { env } from './env.js'; import { dbFailures } from '../utils/metrics.js';
export const pool=new pg.Pool({host:env.DB_HOST,port:env.DB_PORT,database:env.DB_NAME,user:env.DB_USER,password:env.DB_PASSWORD,max:20,idleTimeoutMillis:30000,connectionTimeoutMillis:5000,ssl:env.DB_SSL==='true'?{rejectUnauthorized:true}:false});
pool.on('error',()=>dbFailures.inc());
export async function databaseReady(){try{await pool.query('SELECT 1');return true}catch{dbFailures.inc();return false}}
