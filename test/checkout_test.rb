# frozen_string_literal: true

require_relative 'test_helper'

class CheckoutTest < Minitest::Test
  include Work

  def test_checkout_1
    work 5
  end

  def test_checkout_2
    work 4
  end

  def test_checkout_3
    work 3
  end

  def test_checkout_4
    work 2
  end

  def test_checkout_5
    work 1
  end
end
