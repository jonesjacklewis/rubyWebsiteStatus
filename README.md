# Status Page

A small status page written in Ruby with [Sinatra](https://sinatrarb.com). It checks a list of websites, shows which are up and which are down, and keeps a history of response times so you can see how each site is performing over time.

Each site gets a card showing:

- whether it's **up** or **down**, with its status code and response time
- a **sparkline** of its last 30 response times, with the minimum, average and maximum

The page refreshes itself every 60 seconds, so leaving it open builds up history. It follows your system's light or dark mode.

## Requirements

- Ruby 4.0.10 (the version is pinned in `.ruby-version`, so [rbenv](https://github.com/rbenv/rbenv) picks it up automatically)
- [Bundler](https://bundler.io)

## Getting started

```sh
bundle install
bundle exec ruby app.rb
```

Then open <http://localhost:4567>. Each page load checks every site again and records the results.

## Choosing which sites to check

Sites are listed in `sites.yml`, each with a name and a URL:

```yaml
- name: Portfolio
  url: https://jackljones.com
- name: Treiglad on crates.io
  url: https://crates.io/crates/treiglad
```

Add, remove or rename entries, then refresh the page. There's no need to restart the server.

## How a site is checked

Each site gets one HTTP `GET` request:

| Outcome | Shown as |
|:---|:---|
| Status `200`–`399` | 🟢 up, with the status code and response time |
| Any other status (such as `404` or `500`) | 🔴 down, with the status code and response time |
| No response: unknown domain, refused connection, TLS error, or no answer within 5 seconds | 🔴 down, "no response" |

Requests are sent the way a browser would send them, with an `Accept: text/html` header and a `User-Agent` that names this app. Some sites, crates.io among them, refuse or misroute requests that don't include these.

Only network errors count as "no response". Any other error is a bug, so it's raised and shows up in the terminal; it won't look like a site going down.

## Response time history

Every successful check is saved to a local SQLite database, `urls.db`, which is created automatically on the first check. Each site's sparkline is drawn from its last 30 saved response times, and appears once a site has been checked at least twice.

Only sites that are up are recorded, so the history shows how fast each site responds, not how often it's down.

To start the history again, stop the server and delete `urls.db`. The file is listed in `.gitignore`, so it stays on your machine.

## Project structure

```
├── app.rb          # Sinatra route: checks each site, saves the results, renders the page
├── checker.rb      # Checks a single URL and returns a Result
├── saver.rb        # Saves and reads response times in SQLite (urls.db)
├── sites.yml       # The sites to check
└── views/
    └── index.erb   # The status page, including the SVG sparklines
```

`checker.rb` and `saver.rb` have no web code in them, so the checking and storage logic can be used and tested on their own.

## Roadmap

- [x] Keep a history of checks
- [x] Show a sparkline of response times for each site
- [ ] Record failed checks too, to show uptime as well as speed
- [ ] Check sites on a schedule in the background, not only when the page is loaded

## Licence

[MIT](LICENSE)

---

Made by [Jack Jones](https://jackljones.com).
