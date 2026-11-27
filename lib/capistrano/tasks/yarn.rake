# jsbundling/cssbundling build assets with esbuild + Sass, so node packages must be installed first.
namespace :deploy do
  desc "Install JavaScript dependencies"
  task :yarn_install do
    on roles(:web) do
      within release_path do
        execute :yarn, "install", "--frozen-lockfile", "--non-interactive"
      end
    end
  end
end

before "deploy:assets:precompile", "deploy:yarn_install"
