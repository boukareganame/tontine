import { Controller } from "@hotwired/stimulus"

// Copie le contenu d'un champ (lien d'invitation) dans le presse-papiers
export default class extends Controller {
  static targets = ["source", "button"]

  copy() {
    const text = this.sourceTarget.value
    navigator.clipboard
      .writeText(text)
      .then(() => this.feedback("Copié !"))
      .catch(() => {
        this.sourceTarget.select()
        this.feedback("Sélectionné")
      })
  }

  feedback(label) {
    const original = this.buttonTarget.textContent
    this.buttonTarget.textContent = label
    setTimeout(() => (this.buttonTarget.textContent = original), 1500)
  }
}
