# Status Page

A small status page written in Ruby with [Sinatra](https://sinatrarb.com). It checks a list of websites and shows which are up, which are down, and how quickly each one responded.

```
Status

🟢 Portfolio (200, 109.5 ms)
🟢 Treiglad on crates.io (200, 388.42 ms)
🔴 Should be down (no response)
```

## Requirements

- Ruby 4.0.10 (the version is pinned in `.ruby-version`, so [rbenv](https://github.com/rbenv/rbenv) picks it up automatically)
- [Bundler](https://bundler.io)

## Getting started

```sh
bundle install
bundle exec ruby app.rb
```

Then open <http://localhost:4567>. Each page load checks every site again.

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

## Project structure

```
├── app.rb          # Sinatra route: loads sites.yml, checks each site, renders the page
├── checker.rb      # Checks a single URL and returns a Result
├── sites.yml       # The sites to check
└── views/
    └── index.erb   # The status page
```

`checker.rb` has no web code in it, so the checking logic can be used and tested on its own.

## Roadmap

- [ ] Keep a history of checks
- [ ] Show a sparkline of response times for each site

## Licence

[MIT](LICENSE)

---

Made by [Jack Jones](https://jackljones.com).
