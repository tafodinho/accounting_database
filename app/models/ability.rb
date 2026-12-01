# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user.present?

    # All authenticated users can read everything
    can :read, :all

    # Only admins can create, update, or delete records
    if user.admin?
      can :manage, :all
      can :manage, :financial_statement_import
    end
  end
end
