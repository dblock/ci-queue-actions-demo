# frozen_string_literal: true

require_relative 'test_helper'

class ShippingTest < Minitest::Test
  include Work

  def test_shipping_1
    work 3
  end

  def test_shipping_2
    work 5
  end

  def test_shipping_3
    work 2
  end

  def test_shipping_4
    work 4
  end

  def test_shipping_5
    work 1
  end
end
