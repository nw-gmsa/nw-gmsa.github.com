// Order Status: the order is complete (HL7 v2 OSU^O51, ORC-1 SC, ORC-5 CM), as the RIE raises it from the change to
// the order's Task (TaskGenomicOrderCompleted) in the FHIR Repository.
//
// 1. Event notification: the feed from the FHIR Repository to the Dynamic Router, and from the Dynamic Router to
//    the Content-Based Router. A FHIR Message (MessageHeader + Task) with no subscription information and no
//    destination. Compare the Order Status (O51) Document Messages, which are addressed to the ordering Trust.
// 2. REST Hook channel: a Subscriptions R5 Backport notification Bundle (history), id-only.
// 3. Message channel: the notification Bundle, full-resource, carried in a FHIR Message.
//
// Topic: SubscriptionTopicOrderStatus. The FHIR Repository base URL is a placeholder.

RuleSet: OrderStatusNotificationStatus(subscription, events)
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4"
* parameter[subscription].valueReference.reference = "https://fhir-repository.example.org/fhir/Subscription/{subscription}"
* parameter[topic].valueCanonical = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* parameter[status].valueCode = #active
* parameter[type].valueCode = #event-notification
* parameter[eventsSinceSubscriptionStart].valueString = "{events}"
* parameter[notificationEvent]
  * part[eventNumber].valueString = "{events}"
  * part[eventTimestamp].valueInstant = "2025-02-20T11:00:00+00:00"
  * part[eventFocus].valueReference.reference = "https://fhir-repository.example.org/fhir/Task/TaskGenomicOrderCompleted"

// 1. Event notification: FHIR Repository -> Dynamic Router -> Content-Based Router

Instance: MessageHeaderOrderCompleteEvent
InstanceOf: EventNotification
Title: "Event Notification - Order complete (O51)"
Description: "The event the RIE raises when the order's Task in the FHIR Repository changes to completed (HL7 v2 OSU^O51, ORC-1 SC, ORC-5 CM). It has no destination: the Dynamic Router adds the destinations from the subscriptions."
Usage: #example
* meta.lastUpdated = "2025-02-20T11:00:00+00:00"
* eventCoding = http://terminology.hl7.org/CodeSystem/v2-0003#O51 "OSU – Order Status Update"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus[Patient].reference = "Patient/Patient-OctaviaCHISLETT-9449305552"
* focus[Patient].type = "Patient"
* focus[Patient].identifier.type = $v2-0203#NH
* focus[Patient].identifier.system = $nhs-number
* focus[Patient].identifier.value = "9449305552"
* focus[Resource].reference = "urn:uuid:4c8e2a17-9b3d-4f6a-a2e5-7d1b0c9f3e64"
* focus[Resource].type = "Task"

Instance: OrderCompleteEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Order complete (O51)"
Description: "The feed to the Dynamic Router, and from it to the Content-Based Router: an Event Message with the MessageHeader and the order's Task in a single Bundle. It carries no subscription information, so it doesn't depend on who has subscribed."
Usage: #example
* insert MessageBundle("urn:uuid:e3a7b5c9-1d2f-4e86-b0a4-9c6d8f2e1b37", "2025-02-20T11:00:00+00:00")
* insert EntryDocument("urn:uuid:7f2d9c4e-5a1b-4b83-9e6f-0a3c8d5b2e91", MessageHeaderOrderCompleteEvent)
* insert EntryDocument("urn:uuid:4c8e2a17-9b3d-4f6a-a2e5-7d1b0c9f3e64", TaskGenomicOrderCompleted)

// 2. REST Hook channel (id-only)

Instance: SubscriptionOrderStatusRestHook
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription
Title: "Subscription - Order Status, REST Hook (id-only)"
Description: "Manchester University NHS Foundation Trust (R0A) asks to be told, by REST Hook, when the status of one of its orders changes. The notification is id-only: the subscriber reads the Task back from the FHIR Repository."
Usage: #example
* status = #active
* reason = "Order status for the Trust's own orders"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* criteria.extension[filterCriteria].valueString = "Task?requester=Organization/R0A"
* channel.type = #rest-hook
* channel.endpoint = "https://subscriber.example.org/fhir/notification"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #id-only

Instance: OrderStatusRestHookStatus
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4
Usage: #inline
* insert OrderStatusNotificationStatus(SubscriptionOrderStatusRestHook, 5)

Instance: OrderCompleteRestHookNotification
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4
Title: "Subscription Notification - REST Hook, Order complete (O51), id-only"
Description: "The REST Hook notification POSTed to the subscriber's endpoint. A Subscriptions R5 Backport notification Bundle: the subscription status (Parameters) names the order's Task as the event focus, and the subscriber reads it back."
Usage: #example
* type = #history
* timestamp = "2025-02-20T11:00:01+00:00"
* entry[subscriptionStatus]
  * fullUrl = "urn:uuid:9a4c1e7b-3f8d-4d25-b6e0-2c5a7f9d1b83"
  * resource = OrderStatusRestHookStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionOrderStatusRestHook/$status"
  * response.status = "200"

// 3. Message channel (full-resource)

Instance: SubscriptionOrderStatusMessage
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription
Title: "Subscription - Order Status, Message channel (full-resource)"
Description: "Manchester University NHS Foundation Trust (R0A) is told by FHIR Message, at its EPR, when the status of one of its orders changes. The notification is full-resource: the Task and the patient are in the message."
Usage: #example
* status = #active
* reason = "Order status for the Trust's own orders, to the EPR"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* criteria.extension[filterCriteria].valueString = "Task?requester=Organization/R0A"
* channel.type = #message
* channel.endpoint = "https://epr.example.org/fhir"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #full-resource

Instance: OrderStatusMessageStatus
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4
Usage: #inline
* insert OrderStatusNotificationStatus(SubscriptionOrderStatusMessage, 3)

Instance: OrderStatusMessageNotificationBundle
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4
Usage: #inline
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4"
* type = #history
* timestamp = "2025-02-20T11:00:01+00:00"
* entry[0]
  * fullUrl = "urn:uuid:2b6e8d3f-7c4a-4e19-8f5b-1d9a3c7e5f02"
  * resource = OrderStatusMessageStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionOrderStatusMessage/$status"
  * response.status = "200"
* entry[1]
  * fullUrl = "https://fhir-repository.example.org/fhir/Task/TaskGenomicOrderCompleted"
  * resource = TaskGenomicOrderCompleted
  * request.method = #PUT
  * request.url = "Task/TaskGenomicOrderCompleted"
  * response.status = "200"
// Included by the topic's notification shape (Task:patient). The order (Task:focus) is not included in this
// example, as the ServiceRequest example refers to the rest of its original order message
* entry[2]
  * fullUrl = "https://fhir-repository.example.org/fhir/Patient/Patient-OctaviaCHISLETT-9449305552"
  * resource = Patient-OctaviaCHISLETT-9449305552
  * request.method = #GET
  * request.url = "Patient/Patient-OctaviaCHISLETT-9449305552"
  * response.status = "200"

Instance: MessageHeaderOrderStatusNotification
InstanceOf: http://hl7.org/fhir/StructureDefinition/MessageHeader
Title: "Message Header - Subscription Notification, Order Status, Message channel"
Description: "The MessageHeader of an Order Status Message channel notification to the ordering Trust's EPR. Its focus is the Subscriptions R5 Backport notification Bundle, the second entry in the message."
Usage: #example
* meta.lastUpdated = "2025-02-20T11:00:01+00:00"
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
* focus.reference = "urn:uuid:5d1f3b8a-6e2c-4a97-b4d0-8c7e2a9f6b15"

Instance: OrderCompleteMessageNotification
InstanceOf: BundleMessage
Title: "Subscription Notification - Message channel, Order complete (O51), full-resource"
Description: "The Message channel notification sent to the ordering Trust's EPR using $process-message. A FHIR Message whose MessageHeader focus is the Subscriptions R5 Backport notification Bundle: the subscription status, the order's Task and the patient."
Usage: #example
* insert MessageBundle("urn:uuid:c8b2e4f6-0a9d-4c31-a7e5-3f1b6d8c2a49", "2025-02-20T11:00:01+00:00")
* insert EntryDocument("urn:uuid:1e7a5c3d-8b4f-4d62-9a0e-6f2c4b8d7e13", MessageHeaderOrderStatusNotification)
* insert EntryDocument("urn:uuid:5d1f3b8a-6e2c-4a97-b4d0-8c7e2a9f6b15", OrderStatusMessageNotificationBundle)
