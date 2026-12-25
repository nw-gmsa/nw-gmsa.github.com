Profile:        MessageHeader
Parent:         http://hl7.org/fhir/StructureDefinition/MessageHeader
Id:             MessageHeader
Title:          "Document Message (MessageHeader)"
Description:    "`Messaging` [Document Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/DocumentMessage.html) "

* meta.lastUpdated	1..1 MS

* eventCoding 1..1 MS

* eventCoding from MessageEventVS (required)
* eventCoding ^short = "HL7 v2 trigger event, or a CoW event (order-update) when the focus is a Task"

* destination.receiver.identifier 1..1 MS
* destination.receiver.identifier only OrganisationCode

* sender.identifier 1..1 MS
* sender.identifier only OrganisationCode

* response 0..1 MS
* response ^short = "Mandatory for message acknowledgements."
* response.identifier 1..1 MS
* response.code 1..1 MS

* destination 1..* MS

* focus MS
* obeys nw-mh-focus-1 and nw-mh-focus-order and nw-mh-focus-report and nw-mh-focus-document and nw-mh-event-task

Invariant: nw-mh-focus-1
Description: "A message SHALL have a focus, unless it is an acknowledgement (response present)"
Expression: "response.exists() or focus.exists()"
Severity: #error

Invariant: nw-mh-focus-order
Description: "An order message (O19, O21) SHALL have a ServiceRequest focus (MessageDefinition laboratory-order). Acknowledgements are exempt"
Expression: "(response.empty() and event.ofType(Coding).where(code = 'O21' or code = 'O19').exists()) implies focus.where(type = 'ServiceRequest' or resolve() is ServiceRequest).exists()"
Severity: #error

Invariant: nw-mh-focus-report
Description: "A report message (R01) SHALL have a DiagnosticReport focus (MessageDefinition unsolicited-observation)"
Expression: "(response.empty() and event.ofType(Coding).where(code = 'R01').exists()) implies focus.where(type = 'DiagnosticReport' or resolve() is DiagnosticReport).exists()"
Severity: #error

Invariant: nw-mh-focus-document
Description: "A document message (T02) SHALL have a DocumentReference focus"
Expression: "(response.empty() and event.ofType(Coding).where(code = 'T02').exists()) implies focus.where(type = 'DocumentReference' or resolve() is DocumentReference).exists()"
Severity: #error

Invariant: nw-mh-event-task
Description: "The event code follows the focus: a CoW event (order-update, new-order) when the focus is a Task, otherwise an HL7 v2 event (Table 0003). Acknowledgements are exempt"
Expression: "response.exists() or (focus.where(type = 'Task' or resolve() is Task).exists() = event.ofType(Coding).where(system = 'http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event').exists())"
Severity: #error
