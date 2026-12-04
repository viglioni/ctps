defmodule CtpsWeb.LevelOneFormComponents.Proficiencies do
  use CtpsWeb, :live_component
  use Shared.Monad

  alias Catalog.Data.BackgroundSchema
  alias Catalog.Data.ClassSchema
  alias Catalog.Data.ProficiencyExtendedSchema
  alias Shared.Lens

  @impl true
  def update(assigns, socket) do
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

    socket
    |> assign(assigns)
    |> assignM(bg_skills: bg_skills)
    |> assignM(profs: profs)
    |> return()
  end

  attr :id, :string, required: true
  attr :background_selected, BackgroundSchema, default: nil
  attr :class_selected, ClassSchema, default: nil

  @impl true
  def render(assigns) do
    ~H"""
    <div>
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

        <div>
          <p>E tem salvaguardas em</p>
          <p class="skill skill_selected">
            <.icon name="hero-check" />{Ctps.attr_name(@class_selected.saves.one)}
          </p>
        </div>

        <h3>
          Agora você precisa escolher o que mais você sabe fazer/usar.
        </h3>

        <.pick_proficiencies profs={@profs} />
      </.form_section>
    </div>
    """
  end

  attr :profs, :list, required: true

  defp pick_proficiencies(assigns) do
    picks = assigns.profs |> Enum.filter(& &1.pick)
    assigns = assign(assigns, picks: picks)

    if picks == [] do
      ~H""
    else
      ~H"""
      <div :for={pick <- @picks}>
        <label>
          <input type="radio" name="picks" value={pick.id} />
          {pick.name}
        </label>
      </div>
      """
    end
  end
end
