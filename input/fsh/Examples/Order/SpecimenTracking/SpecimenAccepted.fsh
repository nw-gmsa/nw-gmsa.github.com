// Specimen Tracking: S43 Specimen accepted, as the RIE raises it from a change in the FHIR Repository.
//
// 1. Event notification: the feed from the FHIR Repository to the Dynamic Router, and from the Dynamic
//    Router to the Content-Based Router. A FHIR Message (MessageHeader + Specimen) with no subscription
//    information: the Dynamic Router adds the destinations from the subscriptions.
// 2. REST Hook channel: a Subscriptions R5 Backport notification Bundle (history), id-only.
// 3. Message channel: the same notification Bundle, full-resource, carried in a FHIR Message.
//
// Subscriptions follow the FHIR Subscriptions R5 Backport IG (hl7.fhir.uv.subscriptions-backport.r4 1.1.0).
// The Specimen Tracking topic is identified by its canonical URL. R4 has no SubscriptionTopic resource.
// The FHIR Repository base URL is a placeholder.

Alias: $backport-subscription = http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription
Alias: $backport-notification = http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4
Alias: $backport-status = http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4
Alias: $backport-content = http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-payload-content
Alias: $backport-filter = http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-filter-criteria

RuleSet: SpecimenTrackingStatus(subscription, events)
* parameter[subscription].valueReference.reference = "https://fhir-repository.example.org/fhir/Subscription/{subscription}"
* parameter[topic].valueCanonical = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/specimen-tracking"
* parameter[status].valueCode = #active
* parameter[type].valueCode = #event-notification
* parameter[eventsSinceSubscriptionStart].valueString = "{events}"
* parameter[notificationEvent]
  * part[eventNumber].valueString = "{events}"
  * part[eventTimestamp].valueInstant = "2025-02-01T11:02:10+00:00"
  * part[eventFocus].valueReference.reference = "https://fhir-repository.example.org/fhir/Specimen/SpecimenAccepted"

// The Specimen, accepted by laboratory reception

Instance: SpecimenAccepted
InstanceOf: Specimen
Title: "Specimen - accepted (S43)"
Description: "Whole blood specimen for Octavia CHISLETT, collected at Manchester University NHS Foundation Trust, arrived at and accepted by the North West GLH laboratory reception (IHE SET `S43` Specimen accepted)."
Usage: #example
* meta.versionId = "3"
* meta.lastUpdated = "2025-02-01T11:02:10+00:00"
* identifier[PlacerSpecimenNumber]
  * value = "25GEN-029GN00001"
  * system = "http://www.acme.org/specimen/Beaker"
  * type = $v2-0203#PLAC
  * assigner.identifier.system = $ods-code
  * assigner.identifier.value = "R0A"
* accessionIdentifier.type = $v2-0203#ACSN
* accessionIdentifier.value = "1001166717"
* accessionIdentifier.system = "http://www.example.org/specimen/accession"
* accessionIdentifier.assigner.identifier.system = $ods-code
* accessionIdentifier.assigner.identifier.value = "699X0"
* status = #available
* subject.reference = "Patient/Patient-OctaviaCHISLETT-9449305552"
* subject.display = "Octavia CHISLETT"
* subject.identifier
  * system = $nhs-number
  * value = "9449305552"
* collection.collectedDateTime = "2025-01-29T10:37:26+00:00"
* receivedTime = "2025-02-01T10:37:26+00:00"
* type = $sct#258580003 "Whole blood specimen"

// 1. Event notification: FHIR Repository -> Dynamic Router -> Content-Based Router

Instance: MessageHeaderSpecimenAcceptedEvent
InstanceOf: EventNotification
Title: "Event Notification - Specimen accepted (S43)"
Description: "The event the RIE raises when the Specimen in the FHIR Repository passes the `S43` Specimen accepted signal. It has no destination: the Dynamic Router adds the destinations from the subscriptions."
Usage: #example
* meta.lastUpdated = "2025-02-01T11:02:10+00:00"
* eventCoding = http://terminology.hl7.org/CodeSystem/v2-0003#S43 "Specimen Accepted"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:5b0e7d3a-2f4c-4e8a-9c61-7d2f0a4b8e15"
* focus.type = "Specimen"

Instance: SpecimenAcceptedEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Specimen accepted (S43)"
Description: "The feed to the Dynamic Router, and from it to the Content-Based Router: an Event Message with the MessageHeader and the Specimen in a single Bundle. It carries no subscription information, so it doesn't depend on who has subscribed."
Usage: #example
* insert MessageBundle("urn:uuid:0c9f6a2e-8d41-4b7f-a35e-61e2b9d07c48", "2025-02-01T11:02:10+00:00")
* insert EntryDocument("urn:uuid:a7d3e1f0-6b52-4c9e-8f14-2e5c7b90d3a6", MessageHeaderSpecimenAcceptedEvent)
* insert EntryDocument("urn:uuid:5b0e7d3a-2f4c-4e8a-9c61-7d2f0a4b8e15", SpecimenAccepted)

// 1b. The Task event: the same change seen from the order. The order's Task is in progress, with the accepted
//     Specimen as an input (CoW), and the event is the CoW order-update (focus Task), not S43

Instance: TaskGenomicOrderSpecimenAccepted
InstanceOf: Task
Title: "Task Genomic Test - specimen accepted, in progress"
Description: "The order's Task when the North West GLH accepts the specimen (IHE SET `S43`): `in-progress`, with the accepted Specimen in `Task.input`, as in HL7 Clinical Order Workflows. Raised with the Specimen event, as a second event whose focus is the Task."
Usage: #example
* insert GenomicOrderStatusTask
* status = #in-progress
* businessStatus = ReferralWorkflowStatus#specimen-accepted
* lastModified = "2025-02-01T11:02:10+00:00"
* input[specimen].type = TaskInputOutputParameterType#specimen
* input[specimen].valueReference.reference = "Specimen/SpecimenAccepted"
* input[specimen].valueReference.type = "Specimen"
* input[specimen].valueReference.identifier.type = $v2-0203#PLAC
* input[specimen].valueReference.identifier.system = "http://www.acme.org/specimen/Beaker"
* input[specimen].valueReference.identifier.value = "25GEN-029GN00001"
* input[specimen].valueReference.identifier.assigner.identifier.system = $ods-code
* input[specimen].valueReference.identifier.assigner.identifier.value = "R0A"

Instance: MessageHeaderOrderSpecimenAcceptedEvent
InstanceOf: EventNotification
Title: "Event Notification - Order updated, specimen accepted (order-update)"
Description: "The second event for a specimen accepted: the order's Task changed, so the event is the HL7 Clinical Order Workflows `order-update`, with the Task as focus. Raised with the `S43` Specimen event."
Usage: #example
* meta.lastUpdated = "2025-02-01T11:02:10+00:00"
* eventCoding = http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event#order-update "The message is an update to an existing order"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:3e8b1c6d-4f2a-4d97-a1b5-9c0e7f2d6a84"
* focus.type = "Task"

Instance: OrderSpecimenAcceptedEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Order updated, specimen accepted (order-update)"
Description: "The Task event raised with the Specimen accepted (`S43`) event: the MessageHeader and the order's Task, with the Specimen as an input."
Usage: #example
* insert MessageBundle("urn:uuid:9a4f2d7e-1b6c-4e83-b0d5-7c2e8f1a3b69", "2025-02-01T11:02:10+00:00")
* insert EntryDocument("urn:uuid:c5d8e2a1-7f3b-4a96-8e0c-1b4d6f9a2e37", MessageHeaderOrderSpecimenAcceptedEvent)
* insert EntryDocument("urn:uuid:3e8b1c6d-4f2a-4d97-a1b5-9c0e7f2d6a84", TaskGenomicOrderSpecimenAccepted)

// 2. REST Hook channel (id-only)

Instance: SubscriptionSpecimenTrackingRestHook
InstanceOf: $backport-subscription
Title: "Subscription - Specimen Tracking, REST Hook (id-only)"
Description: "A subscriber asks to be told, by REST Hook, when a specimen is accepted or rejected. The notification is id-only: the subscriber reads the Specimen back from the FHIR Repository."
Usage: #example
* status = #active
* reason = "Specimen accepted or rejected by laboratory reception"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/specimen-tracking"
* criteria.extension[filterCriteria].valueString = "Specimen?status=available,unsatisfactory"
* channel.type = #rest-hook
* channel.endpoint = "https://subscriber.example.org/fhir/notification"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #id-only

Instance: SpecimenTrackingRestHookStatus
InstanceOf: $backport-status
Usage: #inline
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4"
* insert SpecimenTrackingStatus(SubscriptionSpecimenTrackingRestHook, 12)

Instance: SpecimenAcceptedRestHookNotification
InstanceOf: $backport-notification
Title: "Subscription Notification - REST Hook, Specimen accepted (S43), id-only"
Description: "The REST Hook notification POSTed to the subscriber's endpoint. A Subscriptions R5 Backport notification Bundle: the subscription status (Parameters) names the Specimen as the event focus, and the subscriber reads it back."
Usage: #example
* type = #history
* timestamp = "2025-02-01T11:02:11+00:00"
* entry[subscriptionStatus]
  * fullUrl = "urn:uuid:3e8b1c47-9a2d-4f60-b5e3-0d7a6c21f984"
  * resource = SpecimenTrackingRestHookStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionSpecimenTrackingRestHook/$status"
  * response.status = "200"

// 3. Message channel (full-resource)

Instance: SubscriptionSpecimenTrackingMessage
InstanceOf: $backport-subscription
Title: "Subscription - Specimen Tracking, Message channel (full-resource)"
Description: "The ordering Trust is told by FHIR Message when its specimens arrive at the laboratory and are accepted. The notification is full-resource: the Specimen is in the message."
Usage: #example
* status = #active
* reason = "Specimen tracking for the Trust's orders"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/specimen-tracking"
* channel.type = #message
* channel.endpoint = "https://epr.example.org/fhir"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #full-resource

Instance: SpecimenTrackingMessageStatus
InstanceOf: $backport-status
Usage: #inline
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4"
* insert SpecimenTrackingStatus(SubscriptionSpecimenTrackingMessage, 7)

Instance: SpecimenTrackingMessageNotificationBundle
InstanceOf: $backport-notification
Usage: #inline
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4"
* type = #history
* timestamp = "2025-02-01T11:02:11+00:00"
* entry[0]
  * fullUrl = "urn:uuid:8f2a4d61-c3b7-4e09-a1d5-9b6e3f07c2a8"
  * resource = SpecimenTrackingMessageStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionSpecimenTrackingMessage/$status"
  * response.status = "200"
* entry[1]
  * fullUrl = "https://fhir-repository.example.org/fhir/Specimen/SpecimenAccepted"
  * resource = SpecimenAccepted
  * request.method = #PUT
  * request.url = "Specimen/SpecimenAccepted"
  * response.status = "200"

Instance: MessageHeaderSpecimenTrackingNotification
InstanceOf: http://hl7.org/fhir/StructureDefinition/MessageHeader
Title: "Message Header - Subscription Notification, Message channel"
Description: "The MessageHeader of a Message channel notification. Its focus is the Subscriptions R5 Backport notification Bundle, the second entry in the message, as in the R5 message channel example."
Usage: #example
* meta.lastUpdated = "2025-02-01T11:02:11+00:00"
* eventCoding = http://hl7.org/fhir/subscription-notification-type#event-notification "Event Notification"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* destination.receiver.identifier.system = $ods-code
* destination.receiver.identifier.value = "R0A"
* destination.receiver.display = "MANCHESTER UNIVERSITY NHS FOUNDATION TRUST"
* destination.endpoint = "https://epr.example.org/fhir"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:d41c7e95-0b3f-4a68-8e2d-5f9a1c36b07e"

Instance: SpecimenAcceptedMessageNotification
InstanceOf: Bundle
Title: "Subscription Notification - Message channel, Specimen accepted (S43), full-resource"
Description: "The Message channel notification sent to the subscriber's FHIR endpoint using $process-message. A FHIR Message whose MessageHeader focus is the Subscriptions R5 Backport notification Bundle: the subscription status and the Specimen."
Usage: #example
* insert MessageBundle("urn:uuid:6a1f0c83-2e9d-4b57-9c40-e8b3d5a7f216", "2025-02-01T11:02:11+00:00")
* insert EntryDocument("urn:uuid:b2e6f9a4-7c18-4d3e-a05b-3f8c1d6e9a72", MessageHeaderSpecimenTrackingNotification)
* insert EntryDocument("urn:uuid:d41c7e95-0b3f-4a68-8e2d-5f9a1c36b07e", SpecimenTrackingMessageNotificationBundle)
