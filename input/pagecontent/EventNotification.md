### Overview

The Regional Integration Engine (RIE) raises an **event** when a resource in its FHIR Repository changes: a patient's
details are updated, a specimen is accepted, an order is complete. The event goes first to a **Dynamic Router**, which
works out who has subscribed, then to the subscribers and to the existing **Content-Based Router**, which serves the
HL7 v2 and FHIR Message interfaces that are already in place.

<figure>
<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-impl-dynamic-content-router.svg" alt="The Event Message goes to the Dynamic Router, which notifies subscribers by FHIR Message, REST Hook or email, and passes the event and its destinations to the existing Content-Based Router"/>
<figcaption>The Event Message goes to the Dynamic Router, then to subscribers and to the existing Content-Based Router</figcaption>
</figure>
<br clear="all"/>

Subscriptions follow the [FHIR Subscriptions R5 Backport IG](https://hl7.org/fhir/uv/subscriptions-backport/STU1.1/)
(STU 1.1): a subscriber asks for a **topic**, with a filter, a channel and how much content it may have.

### The three forms of a notification

Each change is shown in three forms. The first is used inside the RIE; the other two are what subscribers receive.

| Form | What it is | Used for |
|---|---|---|
| **Event notification** | A FHIR Message ([Bundle Message](StructureDefinition-BundleMessage.html)) holding an [Event Notification](StructureDefinition-EventNotification.html) `MessageHeader` and the resource that changed. The event is an HL7 Table 0003 code (`A31`, `O51`, `S43`). There is no destination and no subscription information | The feed from the FHIR Repository to the Dynamic Router, and from it to the Content-Based Router, which routes on the event code as it routes HL7 v2 messages |
| **REST Hook** notification | A Subscriptions R5 Backport notification Bundle (type `history`), id-only: the subscription status names the resource, and the subscriber reads it back | Subscribers that can call the FHIR Repository |
| **Message channel** notification | The same notification Bundle, full-resource, as the focus of a `MessageHeader` in a FHIR Message | Subscribers with a FHIR Message interface, such as a Trust EPR |
{:.grid}

### Transport

The event notification is a FHIR Message, sent by HTTP `POST` to the router's
[$process-message](https://hl7.org/fhir/R4/messageheader-operation-process-message.html) operation, as other FHIR
Messages are (see [Message Exchange [LTW/MQ]](MQ.html)):

<div class="alert alert-success" role="alert">
POST [base]/$process-message<br/>
Authorization: Bearer {accessToken}<br/>
Content-Type: application/fhir+json<br/>
X-Correlation-ID: {uuid}
</div>

- **The event is in the body.** The event code, source, time and patient are in the `MessageHeader`, so they
  travel with the event onto every hop: from the Dynamic Router to the Content-Based Router, and onto a queue,
  MESH or a file, where HTTP headers are lost.
- **HTTP headers are for transport only**, such as `Authorization` and a correlation id (`X-Correlation-ID`) to
  trace the event across hops. They don't carry the event type. That differs from CloudEvents' binary mode, which
  NHS England's Multicast Notification Service uses.

The subscription notifications are sent as the Subscriptions R5 Backport describes: a REST Hook notification is a
`POST` of the notification Bundle to the subscriber's endpoint (`Subscription.channel.endpoint`), and a Message
channel notification is a FHIR Message, sent as above.

### Topics

R4 has no SubscriptionTopic resource, so each topic is a FHIR 4.3 (R4B) SubscriptionTopic carried as a `Basic`
resource with the R4B SubscriptionTopic cross-version extensions. Subscriptions refer to the topic by its URL, held in
`Basic.identifier`.

| Topic | Events (HL7 Table 0003) | Changes in the FHIR Repository |
|---|---|---|
| [Patient Demographics](Basic-patient-demographics.html) | `A28` add, `A31` update, `A40` merge, `A29` delete | `Patient` created, updated or deleted; a merge makes the duplicate inactive with a `replaced-by` link |
| [Specimen Tracking](Basic-specimen-tracking.html) | `S41` departed, `S42` arrived, `S43` accepted, `S44` rejected | `Specimen` status available or unsatisfactory; departed and arrived are raised from the IHE SET `LAB-40` message |
| [Order Status](Basic-order-status.html) | `O51`: accepted, rejected, cancelled, some results, complete | The order's `Task`: status accepted, rejected, cancelled or completed; business status interim-report |
{:.grid}

### Examples

For each topic, one change is shown in all three forms. Each notification links to the Subscription that asked for it.

| Change | Event notification | REST Hook (id-only) | Message channel (full-resource) |
|---|---|---|---|
| Patient address updated (`A31`) | [Event message](Bundle-PatientUpdatedEventMessage.html) | [Notification](Bundle-PatientUpdatedRestHookNotification.html), [Subscription](Subscription-SubscriptionPatientDemographicsRestHook.html) | [Notification](Bundle-PatientUpdatedMessageNotification.html), [Subscription](Subscription-SubscriptionPatientDemographicsMessage.html) |
| Patient merged (`A40`) | [Event message](Bundle-PatientMergeEventMessage.html), with the [duplicate record](Patient-Patient-Duplicate-R0A-633.html) | | |
| Specimen accepted (`S43`) | [Event message](Bundle-SpecimenAcceptedEventMessage.html) | [Notification](Bundle-SpecimenAcceptedRestHookNotification.html), [Subscription](Subscription-SubscriptionSpecimenTrackingRestHook.html) | [Notification](Bundle-SpecimenAcceptedMessageNotification.html), [Subscription](Subscription-SubscriptionSpecimenTrackingMessage.html) |
| Order complete (`O51`) | [Event message](Bundle-OrderCompleteEventMessage.html) | [Notification](Bundle-OrderCompleteRestHookNotification.html), [Subscription](Subscription-SubscriptionOrderStatusRestHook.html) | [Notification](Bundle-OrderCompleteMessageNotification.html), [Subscription](Subscription-SubscriptionOrderStatusMessage.html) |
{:.grid}

The examples are also grouped by topic on the [Artifacts](artifacts.html) page.

### Compared with IHE PIXm and PMIR

For patients, IHE has two published patterns, and the event notification sits between them:

| | [IHE PIXm [ITI-104]](https://profiles.ihe.net/ITI/PIXm/ITI-104.html) | [IHE PMIR [ITI-93]](https://profiles.ihe.net/ITI/PMIR/ITI-93.html) | Event notification |
|---|---|---|---|
| **What is sent** | The `Patient`, by conditional `PUT` or `DELETE` | A FHIR Message whose `MessageHeader.focus` is a `history` Bundle of the changes | A FHIR Message holding the `MessageHeader` and the changed resource, by `POST [base]/$process-message` |
| **The event** | None: the HTTP interaction is the event | `urn:ihe:iti:pmir:2019:patient-feed`, the same for every change | An HL7 Table 0003 code: `A28`, `A31`, `A40`, `A29` |
| **Merge** | `PUT` of the duplicate: `active` false, `replaced-by` link | `PUT` of the duplicate in the `history` Bundle, as PIXm | `A40`: the duplicate, as PIXm, in the message; the survivor is the patient focus |
| **Resources** | `Patient` | `Patient` | Any resource |
{:.grid}

The Message channel notification has the same shape as the PMIR feed: a FHIR Message whose `MessageHeader.focus` is a
`history` Bundle. The Subscriptions notification adds the subscription status as the Bundle's first entry.

### Notes

- The FHIR Repository base URL (`fhir-repository.example.org`) and the subscriber endpoints are placeholders.
- The Subscriptions R5 Backport package for R4 (`hl7.fhir.uv.subscriptions-backport.r4` 1.1.0) declares FHIR 4.0.0,
  so the IG Publisher reports a version mismatch against this IG's 4.0.1.
- The Message channel is marked draft in the Subscriptions Backport, and the MessageHeader for it isn't defined there.
  The examples follow the R5 message channel example: the `MessageHeader.focus` is the notification Bundle.
