namespace :news do
  desc "Rimuove le notizie con event_date precedente all'ultimo evento passato"
  task cleanup_old: :environment do
    removed = NewsPost.cleanup_outdated!
    puts "Notizie eliminate: #{removed}"
  end
end
