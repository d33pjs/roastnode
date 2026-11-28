class BeanLeftoverDiscard
  class NothingToDiscard < StandardError; end

  def self.call(source:, user:)
    source.with_lock do
      raise NothingToDiscard unless source.leftovers_available?

      adjustment = source.inventory_adjustments.create!(
        workspace: source.workspace, user:, reason: "discard", delta_grams: -source.remaining_grams
      )
      source.update!(remaining_grams: 0)
      Activity::Emitter.record!(
        action: "inventory_adjustment.created", subject: adjustment, workspace: source.workspace,
        actor: user, occurred_at: adjustment.occurred_at
      )
      unless source.finished?
        source.finish!
        Activity::Emitter.record!(action: "bean.finished", subject: source, workspace: source.workspace, actor: user)
      end
      yield source if block_given?
    end
  end
end
