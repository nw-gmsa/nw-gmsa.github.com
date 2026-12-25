Profile:        EventNotification
Parent:         http://hl7.org/fhir/StructureDefinition/MessageHeader
Id:             EventNotification
Title:          "Event Notification (MessageHeader)"
Description:    """
`Messaging` [Event Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventMessage.html): something
has happened to a resource. The event is raised from a change in the FHIR Repository and carries no destination: the
Dynamic Router adds the destinations from the subscriptions. See [Event Notification and Subscription](EventNotification.html).

The focus is the one resource that changed, and it is in the message. The patient is found from it (`Patient`,
`Task.for`, `Specimen.subject`, `DiagnosticReport.subject`, `DocumentReference.subject`). For a merge (`A40`), the
focus is the deprecated patient record, inactive with a `replaced-by` link to the surviving patient by NHS Number, as
in IHE PIXm and PMIR.

One focus, as in the HL7 [Clinical Order Workflows (CoW) Message Header](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/StructureDefinition-cow-message-header.html),
whose focus is 1..1, and as the RIE's FHIR Repository raises its events.
"""

* meta.lastUpdated	1..1 MS

* eventCoding 1..1 MS

* eventCoding from MessageEventVS (required)
* eventCoding ^short = "HL7 v2 trigger event, or a CoW event (order-update) when the focus is a Task"
* obeys nw-mh-event-task

* sender.identifier 1..1 MS
* sender.identifier only OrganisationCode

* destination 0..0
* destination ^short = "No destination: the Dynamic Router adds the destinations"

* focus 1..1 MS
* focus.reference 1..1 MS
* focus.type 1..1 MS
* focus ^short = "The resource that changed, in the message"
* focus ^comment = "The patient is identified from the focus resource, not by a second focus. For a merge (A40), the deprecated Patient record."
