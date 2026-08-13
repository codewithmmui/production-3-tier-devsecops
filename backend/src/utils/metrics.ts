import client from 'prom-client';
export const registry=new client.Registry(); client.collectDefaultMetrics({register:registry,prefix:'task_api_'});
export const requests=new client.Counter({name:'task_api_http_requests_total',help:'HTTP requests',labelNames:['method','route','status_code']});
export const duration=new client.Histogram({name:'task_api_http_request_duration_seconds',help:'HTTP duration',labelNames:['method','route','status_code'],buckets:[.01,.05,.1,.25,.5,1,2,5]});
export const errors=new client.Counter({name:'task_api_http_errors_total',help:'HTTP 5xx responses',labelNames:['method','route']});
export const active=new client.Gauge({name:'task_api_http_active_requests',help:'Active requests'});
export const dbFailures=new client.Counter({name:'task_api_database_failures_total',help:'Database operation failures'});
registry.registerMetric(requests);registry.registerMetric(duration);registry.registerMetric(errors);registry.registerMetric(active);registry.registerMetric(dbFailures);
