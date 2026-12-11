# Local development image. Keep the Ruby and Node versions in step with
# netlify.toml, which sets them for the production build.
FROM ruby:3.4-alpine

# build-base compiles the gems without prebuilt binaries (eventmachine,
# http_parser.rb). Node and npm install pdf.js. Without tzdata, Jekyll ignores
# the timezone in _config.yml and dates posts in UTC.
RUN apk add --no-cache build-base nodejs npm tzdata

WORKDIR /srv/jekyll
