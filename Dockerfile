FROM ruby:3.3-alpine

COPY . bcdice-api/
WORKDIR bcdice-api

RUN apk --no-cache add --virtual .builddeps build-base git \
 && bundle config set without development test \
 && bundle install \
 && gem install racc \
 && cd "$(bundle info --path bcdice)" && bundle exec rake racc \
 && cd /bcdice-api \
 && rm -rf /usr/local/bundle/cache/*.gem \
 && apk del .builddeps

ENV APP_ENV production
EXPOSE 9292
CMD ["bundle", "exec", "rackup", "-E", "deployment", "-p", "9292", "-o", "0.0.0.0"]
