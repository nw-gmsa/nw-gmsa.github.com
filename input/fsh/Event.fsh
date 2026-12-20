Profile:        EventNotification
Parent:         http://hl7.org/fhir/StructureDefinition/MessageHeader
Id:             EventNotification
Title:          "Event Notification (MessageHeader)"
Description:    """
`Messaging` [Event Message](https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventMessage.html): something
has happened to a resource. The event is raised from a change in the FHIR Repository and carries no destination: the
Dynamic Router adds the destinations from the subscriptions. See [Event Notification and Subscription](EventNotification.html).

The focus is the patient (by NHS Number) and, when it is not the patient that changed, the resource that changed. For a
merge (`A40`), the focus is the surviving patient and the deprecated patient record.
"""

* meta.lastUpdated	1..1 MS

* eventCoding 1..1 MS

* eventCoding from http://terminology.hl7.org/ValueSet/v2-0003|3.0.0

* sender.identifier 1..1 MS
* sender.identifier only OrganisationCode

* destination 0..0
* destination ^short = "No destination: the Dynamic Router adds the destinations"

* focus 1..2 MS
* focus.type 1..1 MS
* focus ^short = "The patient (by NHS Number) and the resource that changed"
* obeys nw-ev-patient-1

Invariant: nw-ev-patient-1
Description: "An event notification SHALL have a Patient focus identified by NHS Number"
Expression: "focus.where(type = 'Patient' and identifier.system = 'https://fhir.nhs.uk/Id/nhs-number').exists()"
Severity: #error
