# frozen_string_literal: true

require 'sqlite3'

module Saver
  def self.save(url, time)
    # Open a database (creates the file if it doesn't exist)
    db = SQLite3::Database.new('urls.db')

    # Return rows as hashes instead of arrays (optional, very convenient)
    db.results_as_hash = true

    # Create a table
    db.execute <<-SQL
  CREATE TABLE IF NOT EXISTS response_times (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    url TEXT NOT NULL,
    time INTEGER NOT NULL
  );
    SQL

    # Insert data safely using placeholders (?) to prevent SQL injection
    db.execute('INSERT INTO response_times (url, time) VALUES (?, ?)', [url, time])

    db.close
  end

  def self.extract_all_urls
    db = SQLite3::Database.new('urls.db')
    db.results_as_hash = true
    rows = db.execute('SELECT url FROM response_times')
    db.close
    rows.map { |row| row['url'] }
  end

  def self.extract_times_for_url(url)
    db = SQLite3::Database.new('urls.db')
    db.results_as_hash = true
    rows = db.execute('SELECT time FROM response_times WHERE url = ?', [url])
    db.close
    rows.map { |row| row['time'] }
  end
end
