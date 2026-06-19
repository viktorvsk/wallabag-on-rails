# Wallabag on Rails

A self-hosted **read-it-later** / article-saving application, reimplemented in Ruby on Rails and compatible with the [wallabag](https://wallabag.org) API.

Save web pages for distraction-free reading later: it extracts the readable content of a URL, stores it as an entry, and supports tags, annotations and automatic tagging rules. It exposes a wallabag-compatible REST API (OAuth2 token auth), so existing wallabag mobile apps and browser extensions can talk to this server. Entries can be exported to XML, JSON, TXT, CSV, PDF, EPUB and MOBI.

Content extraction is delegated to a [Graby](https://github.com/viktorvsk/graby-web) HTTP service (configured via `GRABY_WEB_HOST`).

## Requirements

- Ruby 3.3.4
- PostgreSQL
- A reachable [graby-web](https://github.com/viktorvsk/graby-web) instance for article extraction

## Getting started

```sh
bin/setup    # install dependencies and prepare the database
bin/dev      # start the app (see Procfile.dev)
```

Or with Docker:

```sh
docker compose up
```

The wallabag-compatible API surface is documented in [`wallabag.openapi.json`](wallabag.openapi.json).

## Tests

```sh
bundle exec rspec
```
