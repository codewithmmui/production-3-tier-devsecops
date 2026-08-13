export const statuses=['todo','in_progress','completed'] as const; export const priorities=['low','medium','high','critical'] as const;
export type Status=typeof statuses[number]; export type Priority=typeof priorities[number];
export interface Task{id:string;title:string;description:string|null;status:Status;priority:Priority;due_date:string|null;created_at:string;updated_at:string}
