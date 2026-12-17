FROM ruby:3.3-alpine

COPY . bcdice-api/
WORKDIR bcdice-api

RUN apk --no-cache add --virtual .builddeps build-base git \
 && bundle config set without development test \
 && bundle install \
 && gem install racc \
 && BCDICE_DIR=$(bundle info --path bcdice) \
 && find "$BCDICE_DIR/lib" -name "*.y" | while read f; do racc -o "${f%.y}.rb" "$f"; done \
 && rm -rf /usr/local/bundle/cache/*.gem \
 && apk del .builddeps

ENV APP_ENV production
EXPOSE 9292
CMD ["bundle", "exec", "rackup", "-E", "deployment", "-p", "9292", "-o", "0.0.0.0"]
