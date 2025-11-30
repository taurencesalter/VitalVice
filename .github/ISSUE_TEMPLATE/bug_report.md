---
name: "🐛 Bug Report"
description: "Report a bug in VitaVice"
labels: ["bug", "triage"]
body:
  - type: textarea
    id: description
    attributes:
      label: "Describe the bug"
      description: "Clear steps to reproduce + screenshots"
    validations:
      required: true
  - type: textarea
    id: platform
    attributes:
      label: "Platform"
      options:
        - label: "Android"
        - label: "iOS"
        - label: "Windows"
        - label: "macOS"
        - label: "Linux"
        - label: "Web"
