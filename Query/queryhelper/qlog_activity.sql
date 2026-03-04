SELECT 
    job.name AS JobName,
    jobh.run_date AS RunDate,
    jobh.run_time AS RunTime,
    jobh.run_status AS RunStatus
FROM msdb.dbo.sysjobs AS job
LEFT JOIN msdb.dbo.sysjobhistory AS jobh ON job.job_id = jobh.job_id
WHERE job.name = 'NamaJobAnda'
ORDER BY jobh.run_date DESC, jobh.run_time DESC;
