class Topic < ApplicationRecord
  belongs_to :study_group
  belongs_to :created_by
end
