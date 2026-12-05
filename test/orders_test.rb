# frozen_string_literal: true

require_relative 'test_helper'

class OrdersTest < Minitest::Test
  include Work

  def test_orders_1
    work 4
  end

  def test_orders_2
    work 2
  end

  def test_orders_3
    work 5
  end

  def test_orders_4
    work 3
  end

  def test_orders_5
    work 1
  end
end
