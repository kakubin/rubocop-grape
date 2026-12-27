# frozen_string_literal: true

module RuboCop
  module Cop
    module Grape
      # Checks that every endpoint has a description defined by `desc`.
      #
      # Other declarations such as `params` may be placed between `desc` and the endpoint.
      # As in Grape, a `desc` placed before a namespace (e.g. `route_param`) describes
      # only the first endpoint in it.
      #
      # @example
      #   # bad
      #   get do
      #     do_something
      #   end
      #
      #   # good
      #   desc 'This endpoint does something'
      #   get do
      #     do_something
      #   end
      #
      #   # good
      #   desc 'Returns a user'
      #   params do
      #     requires :id, type: Integer
      #   end
      #   route_param :id do
      #     get do
      #       User.find(params[:id])
      #     end
      #   end
      #
      class Desc < Base
        include EndpointHelper

        MSG = 'Define a description for the endpoint using `desc`.'

        def_node_matcher :desc_node?, <<~PATTERN
          {
            (send {nil? self} :desc ...)
            (block (send {nil? self} :desc ...) ...)
          }
        PATTERN

        def_node_matcher :namespace_node?, <<~PATTERN
          (block
            (send {nil? self}
              {:namespace :group :resource :resources :segment :route_param :scope :version} ...)
            ...)
        PATTERN

        def on_block(node)
          return unless endpoint_node?(node)

          add_offense(node) unless described?(node)
        end

        private

        # Excludes calls with a receiver, such as `Faraday.get(url) do ... end`.
        def endpoint_node?(node)
          send_node = http_method_node?(node)
          return false unless send_node

          send_node.receiver.nil? || send_node.receiver.self_type?
        end

        # Looks backward for `desc`, going out through the enclosing namespaces.
        def described?(node)
          boundary = node.left_siblings.reverse_each.find { |sibling| desc_node?(sibling) || desc_consumer?(sibling) }
          return desc_node?(boundary) if boundary

          parent = node.parent
          return false unless parent

          (parent.begin_type? || namespace_node?(parent)) && described?(parent)
        end

        # An endpoint or a namespace uses up any `desc` placed before it.
        def desc_consumer?(node)
          endpoint_node?(node) || namespace_node?(node)
        end
      end
    end
  end
end
