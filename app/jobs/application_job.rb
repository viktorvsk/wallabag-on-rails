class ApplicationJob < ActiveJob::Base
  retry_on ActiveRecord::Deadlocked, wait: :exponentially_longer, attempts: 3

  discard_on ActiveJob::DeserializationError

  around_perform do |_job, block|
    ActiveRecord::Base.connection_pool.with_connection do
      block.call
    end
  end
end
