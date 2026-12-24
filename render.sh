#!/usr/bin/env bash
# Render build script for Rails + PostgreSQL
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean

# Create database if needed, run all migrations, and seed initial admin/store data on first deploy
bundle exec rails db:prepare
bundle exec rails runner 'Rails.application.load_seed if AdminUser.none?'
