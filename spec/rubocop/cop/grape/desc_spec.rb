# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Grape::Desc, :config do
  context 'when "desc" is defined' do
    it 'accepts "desc" right before the endpoint' do
      expect_no_offenses(<<~RUBY)
        desc 'This endpoint does something'
        get do
          do_something
        end
      RUBY
    end

    it 'accepts "desc" with a block' do
      expect_no_offenses(<<~RUBY)
        desc 'This endpoint does something' do
          params (configuration[:entity] || API::Entities::Status).documentation
        end
        get do
          do_something
        end
      RUBY
    end

    it 'accepts other declarations between "desc" and the endpoint' do
      expect_no_offenses(<<~RUBY)
        desc 'This endpoint does something'
        params do
          requires :id, type: Integer
        end
        route_setting :auth, false
        get do
          do_something
        end
      RUBY
    end

    it 'accepts "desc" placed before the enclosing namespaces' do
      expect_no_offenses(<<~RUBY)
        desc 'This endpoint does something'
        params do
          requires :id, type: Integer
        end
        namespace :users do
          route_param :id do
            get do
              do_something
            end
          end
        end
      RUBY
    end
  end

  context 'when "desc" is not defined' do
    it 'registers an offense for a top-level endpoint' do
      expect_offense(<<~RUBY)
        get do
        ^^^^^^ Define a description for the endpoint using `desc`.
          do_something
        end
      RUBY
    end

    %w[get post put patch delete].each do |http_method|
      it "registers an offense for `#{http_method}`" do
        expect_offense(<<~RUBY, http_method: http_method)
          resource :users do
            #{http_method} :path do
            ^{http_method}^^^^^^^^^ Define a description for the endpoint using `desc`.
              do_something
            end
          end
        RUBY
      end
    end

    it 'registers an offense when only "params" is defined' do
      expect_offense(<<~RUBY)
        params do
          requires :id, type: Integer, desc: 'ID'
        end
        get do
        ^^^^^^ Define a description for the endpoint using `desc`.
          do_something
        end
      RUBY
    end

    it 'does not reuse "desc" of the preceding endpoint' do
      expect_offense(<<~RUBY)
        resource :users do
          desc 'This endpoint does something'
          get do
            do_something
          end

          post do
          ^^^^^^^ Define a description for the endpoint using `desc`.
            do_something
          end
        end
      RUBY
    end

    it 'applies "desc" before a namespace only to its first endpoint' do
      expect_offense(<<~RUBY)
        desc 'This endpoint does something'
        route_param :id do
          get do
            do_something
          end

          put do
          ^^^^^^ Define a description for the endpoint using `desc`.
            do_something
          end
        end

        post do
        ^^^^^^^ Define a description for the endpoint using `desc`.
          do_something
        end
      RUBY
    end
  end

  it 'ignores HTTP method calls with a receiver' do
    expect_no_offenses(<<~RUBY)
      desc 'This endpoint does something'
      get do
        Faraday.get(url) do |request|
          request.headers = headers
        end
      end
    RUBY
  end
end
