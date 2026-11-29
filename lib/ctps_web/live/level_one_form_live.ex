defmodule CtpsWeb.LevelOneFormLive do
  alias Catalog.Data.ProficiencyExtendedSchema
  alias Catalog.Data.ProficiencySchema
  alias Shared.Lens
  alias Shared.ErrorM
  alias Shared.Data
  alias Catalog.Data.BackgroundSchema
  alias CtpsWeb.Components.SimpleTable
  alias Catalog.Data.Backgrounds
  alias Catalog.Data.ClassSchema
  alias Catalog.Data.Classes

  alias Ctps.Data.LevelOneFormSchema
  use CtpsWeb, :live_view
  use Shared.Monad

  alias CtpsWeb.LevelOneFormComponents.BackgroundSelector

  @attr_costs [
    {"Valor", "Custo"},
    {8, 0},
    {9, 1},
    {10, 2},
    {11, 3},
    {12, 4},
    {13, 5},
    {14, 7},
    {15, 9}
  ]

  @spec mount(any(), any(), socket()) :: M.ok(socket())
  def mount(_params, _session, socket) do
    form = %LevelOneFormSchema{} |> LevelOneFormSchema.changeset(%{}) |> to_form()

    classes_options =
      Classes.list()
      |> fmap_compose(fn %ClassSchema{name: name, slug: slug} -> {name, slug} end)

    backgrounds = Backgrounds.list(order_by: :name)

    socket
    |> assign(errorM: [])
    |> assign(form: form)
    |> assignM(classes_options: classes_options)
    |> assignM(backgrounds: backgrounds)
    |> assign(background_selected: nil)
    |> assign(class_selected: nil)
    |> assign(attrs_coins: 27)
    |> assign(attr_costs: @attr_costs)
    |> return()
  end

  # GAMBI DEV: pré-seleciona wizard + andarilho. Remover.
  def handle_params(_params, _url, socket) do
    class_slug = "wizard"
    bg_slug = "wayfarer"

    form =
      %LevelOneFormSchema{}
      |> LevelOneFormSchema.changeset(%{class_slug: class_slug, background_slug: bg_slug})
      |> to_form()

    bg_selectedM =
      socket.assigns.backgrounds
      |> Enum.find(&(&1.slug == bg_slug))
      |> Data.fetch_proficiencies()

    class_selectedM =
      class_slug
      |> Classes.get_one()
      |> Data.fetch_proficiencies()

    socket
    |> assign(form: form)
    |> assignM(background_selected: bg_selectedM)
    |> assignM(class_selected: class_selectedM)
    |> return(:noreply)
  end

  def handle_event("validate", %{"level_one_form_schema" => params}, socket) do
    form =
      %LevelOneFormSchema{}
      |> LevelOneFormSchema.changeset(params)
      |> Map.put(:action, :validate)
      |> to_form()

    {:noreply, assign(socket, :form, form)}
  end

  def handle_event("class-select", %{"level_one_form_schema" => %{"class_slug" => slug}}, socket) do
    class =
      slug
      |> Classes.get_one()
      |> Data.fetch_proficiencies()

    socket
    |> assignM(class_selected: class)
    |> return(:noreply)
  end

  def handle_info({:bg_selected, slug}, socket) do
    class_slug = socket.assigns.form[:class_slug].value

    form =
      %LevelOneFormSchema{}
      |> LevelOneFormSchema.changeset(%{background_slug: slug, class_slug: class_slug})
      |> to_form()

    bg_selectedM =
      socket.assigns.backgrounds
      |> Enum.find(&(&1.slug == slug))
      |> Data.fetch_proficiencies()

    socket
    |> assign(form: form)
    |> assignM(background_selected: bg_selectedM)
    |> return(:noreply)
  end

  @spec render(socket()) :: rendered()
  def render(assigns) do
    ~H"""
    <.container>
      <.monad_errors errorM={@errorM} />
      <.form for={@form} phx-change="validate" class="flex flex-col gap-3">
        <.classes_and_backgrounds
          form={@form}
          classes_options={@classes_options}
          backgrounds={@backgrounds}
          background_selected={@background_selected}
        />

        <.skills background_selected={@background_selected} class_selected={@class_selected} />
      </.form>
    </.container>
    """
  end

  attr :errorM, :list

  defp monad_errors(assigns) do
    ~H"""
    <div :if={@errorM != []}>
      <.list :for={%ErrorM{} = error <- @errorM}>
        <:item title="⚠️ Erros!! Mande print para a Laura ⚠️">
          <p>{error.msg} <span>{error.kind}</span></p>
        </:item>
      </.list>
      <.hline />
    </div>
    """
  end

  defp classes_and_backgrounds(assigns) do
    ~H"""
    <.form_section>
      <:title>Quem é e de onde vem?</:title>
      <div class="gap-2">
        <.input
          field={@form[:class_slug]}
          type="select"
          label="Classe"
          options={@classes_options}
          prompt="Escolha uma classe"
          phx-change="class-select"
        />

        <.live_component
          module={BackgroundSelector}
          id="background-selector"
          form={@form}
          backgrounds={@backgrounds}
        />

        <p :if={@background_selected}>{@background_selected.description}</p>
      </div>
    </.form_section>
    """
  end

  attr :background_selected, BackgroundSchema, default: nil
  attr :class_selected, ClassSchema, default: nil

  defp skills(assigns) do
    bg_skills =
      assigns
      |> Lens.getM([:background_selected, :extended_proficiencies])
      |> fmap(&Enum.filter(&1, fn p -> p.kind == :skill end))
      |> ensure_non_empty()

    bg_prof =
      assigns
      |> Lens.getM([:background_selected, :extended_proficiencies])
      |> fmap(&Enum.filter(&1, fn p -> p.kind != :skill end))

    class_prof =
      assigns
      |> Lens.getM([:class_selected, :extended_proficiencies])
      |> fmap(&Enum.filter(&1, fn p -> p.kind != :skill end))

    profs = liftA2(bg_prof, class_prof, &++/2)

    assigns =
      assigns
      |> assignM(bg_skills: bg_skills)
      |> assignM(profs: profs)

    ~H"""
    <.form_section
      :if={@background_selected && @class_selected}
      id="skill_section"
      class="flex flex-col gap-2"
    >
      <:title>O que você sabe fazer</:title>
      <:subtitle>você ganha +2 nas rolagens</:subtitle>
      <p>
        Por ser {@class_selected.name} e {@background_selected.name}, você ganha proficiência nas seguintes perícias:
      </p>
      <div class="flex flex-wrap gap-2">
        <div :for={%ProficiencyExtendedSchema{} = skill <- @bg_skills} class="skill_container">
          <p class="skill skill_selected">
            <.icon name="hero-check" class="size-4" /> {skill.name}
            <span class="attr-tag">{skill.skill_attr}</span>
          </p>
        </div>
      </div>

      <div :if={@profs != []} class="flex flex-col gap-2">
        <p>E também sabe usar:</p>
        <div class="flex flex-wrap gap-2">
          <div :for={%ProficiencyExtendedSchema{} = prof <- @profs} class="skill_container">
            <p :if={!prof.pick and prof.quantity == 1} class="skill skill_selected">
              <.icon name="hero-check" />{prof.name}
            </p>
          </div>
        </div>
      </div>
    </.form_section>
    """
  end

  defp attributes(assigns) do
    ~H"""
    <h2>Atributos base</h2>

    <p>Escolha (compre) seus attributos totalizando {@attrs_coins} pontos de custo:</p>

    <SimpleTable.simple_table
      data={@attr_costs}
      id="attr_costs"
      transpose
      class="border-collapse mx-auto my-4 w-auto text-xs [&_td]:border [&_td]:border-base-content/40 [&_td]:px-1.5 [&_td]:py-0.5 [&_td]:text-center [&_td]:min-w-[1.5rem] [&_td:first-child]:tracking-wider [&_td:first-child]:uppercase [&_td:first-child]:px-2"
    />
    """
  end
end
