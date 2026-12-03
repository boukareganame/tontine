import { Controller } from "@hotwired/stimulus"

// Réordonne la liste des bénéficiaires (monter / descendre / tirage au sort)
// et renumérote les tours ; les champs cachés order[] suivent l'ordre du DOM.
export default class extends Controller {
  static targets = ["list", "item", "position", "date"]
  static values = { dates: Array }

  up(event) {
    this.move(this.itemFor(event), -1)
  }

  down(event) {
    this.move(this.itemFor(event), 1)
  }

  shuffle() {
    const items = [...this.itemTargets]
    for (let i = items.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1))
      ;[items[i], items[j]] = [items[j], items[i]]
    }
    items.forEach((item) => this.listTarget.appendChild(item))
    this.renumber()
  }

  itemFor(event) {
    return event.target.closest("[data-order-target~='item']")
  }

  move(item, delta) {
    const items = [...this.itemTargets]
    const index = items.indexOf(item)
    const target = index + delta
    if (index === -1 || target < 0 || target >= items.length) return

    if (delta < 0) {
      this.listTarget.insertBefore(item, items[target])
    } else {
      this.listTarget.insertBefore(items[target], item)
    }
    this.renumber()
  }

  renumber() {
    this.itemTargets.forEach((item, index) => {
      const position = item.querySelector("[data-order-target~='position']")
      const date = item.querySelector("[data-order-target~='date']")
      if (position) position.textContent = index + 1
      if (date && this.datesValue[index]) date.textContent = this.datesValue[index]
    })
  }
}
