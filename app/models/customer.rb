# Represents an API customer who owns orders and authenticates via email-issued JWTs.
class Customer < ApplicationRecord
  has_many :orders, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end
