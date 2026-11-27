# Replace with your server. The deploy user needs SSH access, rbenv, Node + Yarn and the .env file in shared/.
server ENV.fetch("DEPLOY_HOST", "203.0.113.10"), user: "deploy", roles: %w[app db web]

set :rails_env, "production"
