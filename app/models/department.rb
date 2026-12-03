class Department < ApplicationRecord
  # dependent:nullify is used cause when a depart is deleted, its associated issues wont be deleted. and their
  #depart_id will simply become nil this is imp cause we donot wanna lose citizen reported issues
  #just because a depart is removed
  has_many :users, dependent: :nullify
  has_many :issues, dependent: :nullify


  validates :name, presence: true, uniqueness: { case_sensitive: false }
end