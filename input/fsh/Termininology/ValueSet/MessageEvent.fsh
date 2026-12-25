// Message event codes: HL7 v2 trigger events, and the HL7 Clinical Order Workflows (CoW) events for a message whose
// focus is a Task. See the MessageHeader and EventNotification profiles (invariant nw-mh-event-task).

Alias: $cow-event = http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event

ValueSet: MessageEventVS
Id: message-event
Title: "Message Event"
Description: """
The event codes for `MessageHeader.eventCoding`. The code follows the message's focus:

- **HL7 v2 trigger events** ([Table 0003](http://terminology.hl7.org/ValueSet/v2-0003)) when the focus is the resource the
  event is about: `O21` (ServiceRequest), `R01` (DiagnosticReport), `A28`, `A31`, `A40` (Patient), `S43` (Specimen),
  `T01`, `T02` (DocumentReference).
- **HL7 [Clinical Order Workflows (CoW)](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/) events**
  ([message-header-event](https://build.fhir.org/ig/HL7/fhir-cow-ig/en/ValueSet-message-header-event.html),
  1.0.0-ballot) when the focus is a `Task`: `order-update` for an order status update, the FHIR equivalent of HL7 v2
  `OSU^O51` ([PCC-55](PCC-55.html), [PCC-56](PCC-56.html), [PCC-57](PCC-57.html)). `new-order` is for a CoW new order,
  whose focus is a Task with the ServiceRequest in `Task.focus`; our orders (`O21`) have the ServiceRequest as focus.

The link to the HL7 v2 message is kept in `MessageHeader.definition` (for example
[Referral Order Status (O51)](MessageDefinition-referral-order-status.html)).
"""
* ^experimental = false
* include codes from valueset http://terminology.hl7.org/ValueSet/v2-0003|3.0.0
* $cow-event#new-order "The message is about a new order being placed"
* $cow-event#order-update "The message is an update to an existing order"
