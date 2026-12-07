defmodule CtpsWeb.LevelOneFormComponents.Proficiencies do
  alias Catalog.Data.AttrPair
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
          Por ser <b>{@class_selected.name}</b>
          e <b>{@background_selected.name}</b>, você ganha proficiência nas seguintes perícias:
        </p>

        <.prof_items profs={@bg_skills} />

        <div :if={@profs != []}>
          <p>Sabe usar:</p>
          <.prof_items profs={@profs} />
        </div>

        <p>E tem salvaguardas em</p>
        <div class="skills_container">
          <div :for={save <- AttrPair.to_list(@class_selected.saves)} class="skill skill_selected">
            <.icon name="hexagon-check" class="size-6" />
            <div class="skill_body">
              <p>{Ctps.attr_name(save)}</p>
              <span>{@class_selected.name}</span>
            </div>
          </div>
        </div>

        <.spacing />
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
      <p>Escolha um entre as seguinte opções:</p>
      <.prof_items profs={@picks} selectable={true} />
      """
    end
  end

  attr :profs, :list, required: true
  attr :selectable, :boolean, default: false

  defp prof_items(assigns) do
    ~H"""
    <div class="skills_container" role={if @selectable, do: "radiogroup"}>
      <.prof_item
        :for={%ProficiencyExtendedSchema{} = prof <- @profs}
        prof={prof}
        selectable={@selectable}
        selected={not @selectable}
        disabled={not @selectable}
      />
    </div>
    """
  end

  attr :prof, ProficiencyExtendedSchema, required: true
  attr :selectable, :boolean, default: false
  attr :selected, :boolean, default: false
  attr :disabled, :boolean, default: false

  defp prof_item(%{selectable: true} = assigns) do
    ~H"""
    <label class="skill">
      <input type="radio" name="picks" value={@prof.id} class="sr-only" />
      <.icon name="hexagon" class="size-6 icon_unchecked" />
      <.icon name="hexagon-check" class="size-6 icon_checked" />
      <div class="skill_body">
        <p>
          {@prof.name}
          <span :if={@prof.skill_attr} class="attr-tag">{@prof.skill_attr}</span>
        </p>
        <span :if={@prof.origin}>{@prof.origin}</span>
      </div>
    </label>
    """
  end

  defp prof_item(assigns) do
    ~H"""
    <div class={["skill", @selected && "skill_selected", @disabled && "skill_disabled"]}>
      <.icon name={if @selected, do: "hexagon-check", else: "hexagon"} class="size-6" />
      <div class="skill_body">
        <p>
          {@prof.name}
          <span :if={@prof.skill_attr} class="attr-tag">{@prof.skill_attr}</span>
        </p>
        <span :if={@prof.origin}>{@prof.origin}</span>
      </div>
    </div>
    """
  end
end
