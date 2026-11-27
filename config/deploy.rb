lock "~> 3.19"

set :application, "automarket"
set :repo_url, ENV.fetch("REPO_URL", "git@github.com:your-account/automarket.git")
set :branch, ENV.fetch("BRANCH", "main")
set :deploy_to, "/var/www/automarket"
set :keep_releases, 5

set :rbenv_type, :user
set :rbenv_ruby, File.read(".ruby-version").strip.delete_prefix("ruby-")

# Secrets (.env) live only on the server; uploads and logs survive between releases.
append :linked_files, ".env", "config/master.key"
append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "public/uploads", "vendor/bundle", "node_modules"

set :puma_bind, "unix://#{shared_path}/tmp/sockets/puma.sock"
set :puma_service_unit_env_vars, [ "RAILS_ENV=production", "WEB_CONCURRENCY=2", "PUMA_BIND=unix://#{shared_path}/tmp/sockets/puma.sock" ]
set :sidekiq_config_files, [ "sidekiq.yml" ]
