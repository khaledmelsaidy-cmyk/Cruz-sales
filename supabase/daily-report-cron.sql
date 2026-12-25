-- CRUZ Sales: daily email report scheduler
-- Prerequisites:
-- 1) Deploy Supabase Edge Function "daily-report" with verify_jwt=false.
-- 2) In Supabase Dashboard > Edge Functions > Secrets, set:
--    CRON_SECRET = a random secret (at least 32 characters)
--    RESEND_API_KEY = a Resend Sending access API key
--    REPORT_FROM_EMAIL = sender address on a verified Resend domain
--    (SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are supplied by Supabase)
-- 3) Replace the placeholder below with the EXACT same CRON_SECRET value,
--    then run this file once in Supabase SQL Editor. Never commit the real secret.

create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;

select vault.create_secret(
  'REPLACE_WITH_THE_SAME_CRON_SECRET_FROM_EDGE_FUNCTION_SECRETS',
  'cruz_report_cron_secret'
)
where not exists (
  select 1 from vault.secrets where name = 'cruz_report_cron_secret'
);

select cron.unschedule(jobid)
from cron.job
where jobname = 'cruz-daily-email-report';

select cron.schedule(
  'cruz-daily-email-report',
  '24 hours',
  $$
    select net.http_post(
      url := 'https://mtbkmgaflgdbukwneavd.supabase.co/functions/v1/daily-report',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-cron-secret', (
          select decrypted_secret
          from vault.decrypted_secrets
          where name = 'cruz_report_cron_secret'
        )
      ),
      body := jsonb_build_object('trigger', 'scheduled'),
      timeout_milliseconds := 30000
    );
  $$
);
