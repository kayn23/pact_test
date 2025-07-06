module Validations
  module StringArrayValidator
    extend ActiveSupport::Concern

    private

    def string_array?(arr)
      arr.is_a?(Array) && arr.all? { |i| i.is_a?(String) }
    end

    def string_array_validation(sym)
      errors.add(sym, "must contain only strings") unless string_array?(params[sym])
    end
  end
end
