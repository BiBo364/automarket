# Puma: WEB_CONCURRENCY worker processes × RAILS_MAX_THREADS threads.
# Keep database.yml max_connections ≥ RAILS_MAX_THREADS.
threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

if ENV["PUMA_BIND"]
  # Production behind Nginx: Capistrano sets a unix socket (see config/deploy.rb).
  bind ENV["PUMA_BIND"]
else
  port ENV.fetch("PORT", 3000)
end

workers ENV.fetch("WEB_CONCURRENCY", 0).to_i
# Load the app once, then fork workers — less memory thanks to copy-on-write.
preload_app! if ENV.fetch("WEB_CONCURRENCY", 0).to_i > 1

# Allow puma to be restarted by `bin/rails restart` command.
plugin :tmp_restart

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
