# RuboCop Grape

[![Ruby](https://github.com/kakubin/rubocop-grape/actions/workflows/main.yml/badge.svg?branch=main)](https://github.com/kakubin/rubocop-grape/actions/workflows/main.yml?query=branch%3Amain)

[RuboCop](https://github.com/rubocop/rubocop) extension for [Grape](https://rubygems.org/gems/grape/versions/0.16.2).

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'rubocop-grape'
```

And then execute:

    $ bundle install

## Usage

You need to tell RuboCop to load the Grape extension. There are three
ways to do this:

### RuboCop configuration file

Put this into your `.rubocop.yml`.

```yaml
plugins: rubocop-grape
```

Alternatively, use the following array notation when specifying multiple extensions.

```yaml
plugins:
  - rubocop-other-extension
  - rubocop-grape
```

Now you can run `rubocop` and it will automatically load the RuboCop Grape
cops together with the standard cops.

> [!NOTE]
> The plugin system is supported in RuboCop 1.72+. In earlier versions, use `require` instead of `plugins`.

## Releasing

Gems are published from GitHub Actions with [Trusted Publishing](https://guides.rubygems.org/trusted-publishing/), never from a local machine.

1. Update `lib/rubocop/grape/version.rb` and `CHANGELOG.md`, and merge them into `main`.
2. Run `bundle exec rake release` on an up-to-date `main`. This only pushes the `vX.Y.Z` tag.
3. Approve the `release` environment deployment on GitHub.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/kakubin/rubocop-grape.
