# frozen_string_literal: true

require_relative 'test_helper'

class BillingTest < Minitest::Test
  include Work

  def test_billing_1
    work 3
  end

  def test_billing_2
    work 5
  end

  def test_billing_3
    work 2
  end

  def test_billing_4
    work 4
  end

  def test_billing_5
    work 1
  end
end
