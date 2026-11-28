class BeanImportLinksController < ApplicationController
  allow_unauthenticated_access
  before_action :no_store

  def new
    @values = {}
  end

  def create
    @values = params.expect(coffee: BeanImportTemplate::FIELDS).to_h
    template = BeanImportTemplate.encode(@values)
    @import_url = bean_link_import_url(bean_template: template)
    render :new
  rescue BeanImportTemplate::Invalid
    @link_error = t("bean_import_links.new.invalid")
    render :new, status: :unprocessable_entity
  end

  private
    def no_store
      response.headers["Cache-Control"] = "no-store"
    end
end
