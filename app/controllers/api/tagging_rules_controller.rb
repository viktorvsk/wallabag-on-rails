module Api
  class TaggingRulesController < BaseController
    def export
      rules = current_user.tagging_rules.map do |rule|
        rule.rule
      end

      render json: rules
    end
  end
end
