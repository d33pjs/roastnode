class BeanLinkImportsController < ApplicationController
  before_action :authorize_workspace_write!
  before_action :no_store
  rate_limit to: 12, within: 1.minute, by: -> { Current.user.id }, only: :create, with: -> {
    render_error(:rate_limited, status: :too_many_requests)
  }

  def new
  end

  def show
    render_preview(BeanImportTemplate.decode(params[:bean_template]))
  rescue BeanImportTemplate::Invalid
    render_error(:invalid)
  end

  def create
    uri, query = parse_link(params[:bean_link])

    if uri.path == "/#{BeanImportTemplate::PATH}" && query.keys == [ "bean_template" ]
      render_preview(BeanImportTemplate.decode(query["bean_template"]))
    elsif (code = BeanconquerorBeanLink.code(uri, query))
      render_preview(BeanconquerorBeanLink.attributes(code), beanconqueror: true)
    else
      render_error(:invalid)
    end
  rescue BeanImportTemplate::Invalid, URI::InvalidURIError, ArgumentError
    render_error(:invalid)
  rescue BeanconquerorBeanLink::Unavailable
    render_error(:unavailable)
  end

  private
    def parse_link(link)
      raise BeanImportTemplate::Invalid unless link.is_a?(String) && link.bytesize <= 3_000

      @bean_link = link.strip
      uri = URI.parse(@bean_link)
      raise BeanImportTemplate::Invalid unless uri.is_a?(URI::HTTP) && uri.host.present? && uri.userinfo.nil?

      pairs = URI.decode_www_form(uri.query.to_s)
      raise BeanImportTemplate::Invalid unless pairs.one?

      [ uri, pairs.to_h ]
    end

    def render_preview(attributes, beanconqueror: false)
      @bean = current_workspace.beans.new(attributes)
      @bean.remaining_grams = @bean.bag_size_grams
      @bean.prepare_record_links_for_form
      @bean_import_notice = beanconqueror ? :beanconqueror_review : :review
      render "beans/new"
    end

    def render_error(message, status: :unprocessable_entity)
      @link_error = t("bean_link_imports.errors.#{message}")
      render :new, status:
    end

    def no_store
      response.headers["Cache-Control"] = "no-store"
    end
end
