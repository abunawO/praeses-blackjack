# syntax=docker/dockerfile:1

ARG RUBY_VERSION=3.2.2
FROM ruby:${RUBY_VERSION}-slim

WORKDIR /app

# Install minimal runtime and build deps for Rails + SQLite
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential libsqlite3-dev curl && \
    rm -rf /var/lib/apt/lists/*

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

EXPOSE 3000
CMD ["sh", "-c", "bin/rails db:prepare && bin/rails server -b 0.0.0.0 -p 3000"]
