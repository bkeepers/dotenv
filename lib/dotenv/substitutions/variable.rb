require "English"

module Dotenv
  module Substitutions
    # Substitute variables in a value.
    #
    #   HOST=example.com
    #   URL="https://$HOST"
    #
    module Variable
      class << self
        VARIABLE = /
          (\\)?         # is it escaped with a backslash?
          (\$)          # literal $
          (?!\()        # shouldn't be followed by parenthesis
          \{?           # allow brace wrapping
          ([A-Z0-9_]+)? # optional alpha nums
          \}?           # closing brace
        /xi

        def call(value, env, escape_for_double_quotes: false)
          value.gsub(VARIABLE) do |variable|
            match = $LAST_MATCH_INFO

            if match[1] == "\\"
              variable[1..]
            elsif match[3]
              replacement = env[match[3]] || ENV[match[3]] || ""
              escape_for_double_quotes ? escape_quoted_value(replacement) : replacement
            else
              variable
            end
          end
        end

        private

        def escape_quoted_value(value)
          value.gsub(/[\\"]/) { |char| "\\#{char}" }
        end
      end
    end
  end
end
