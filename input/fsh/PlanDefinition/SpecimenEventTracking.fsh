Instance:   SpecimenEventTracking
InstanceOf: PlanDefinition
Title:      "Specimen Transportation and Management (IHE SET)"
Usage:      #definition

* name = "SpecimenEventTracking"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
The physical journey of a specimen from the patient to the laboratory, alongside (but distinct from) the
electronic Laboratory Order (LAB-1), with each step reported as an IHE Specimen Event Tracking (SET)
event. A Specimen Event Informer at each step sends a specimen event (LAB-40) to the Specimen Event
Tracker. Event codes are from HL7 Table 0003. At the laboratory the specimen is reconciled with its
order, or the order is transcribed from the specimen and its paperwork if it has not arrived
electronically. Today this is generally a manual process; IHE SET is at Trial Implementation and is not
adopted here.
"""
* purpose = "Describes the process on the [Specimen Transportation and Management](SpecimenTransportationAndManagement.html) page as a FHIR workflow definition."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE PaLM Specimen Event Tracking (SET)"
* relatedArtifact[=].url = "https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "Specimen Transportation and Management"
* relatedArtifact[=].url = "https://nw-gmsa.github.io/en/SpecimenTransportationAndManagement.html"
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)

* action[+].id = "create-request"
* action[=].title = "Create the test request (LAB-1)"
* action[=].description = "The Order Placer creates the test request. It may be sent electronically ahead of the specimen, or printed and sent with it."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR or order comms)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

* action[+].id = "collect-specimen"
* action[=].title = "Collect the specimen (S39)"
* action[=].description = "The specimen is collected into a labelled container (a GS1 GIAI per specimen carrier). Specimen event S39, specimen collection successful (S40 if unsuccessful), sent on LAB-40."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Specimen collection (Specimen Event Informer)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "IHE SET LAB-40 specimen event"
* action[=].documentation[=].url = "https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf"
* action[=].relatedAction[+].actionId = "create-request"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "ship-specimen"
* action[=].title = "Package and ship (S41)"
* action[=].description = "The container is packaged, usually with a printed copy of the test request, and shipped with a tracking number (a GS1 SSCC for the package). Specimen event S41, specimen departed, sent on LAB-40."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Dispatch and courier (Specimen Event Informer)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "IHE SET LAB-40 specimen event"
* action[=].documentation[=].url = "https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf"
* action[=].relatedAction[+].actionId = "collect-specimen"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "receive-specimen"
* action[=].title = "Receive the specimen (S42)"
* action[=].description = "The package is received at laboratory specimen reception. Specimen event S42, specimen arrived, sent on LAB-40."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Laboratory reception (Specimen Event Informer)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "IHE SET LAB-40 specimen event"
* action[=].documentation[=].url = "https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf"
* action[=].relatedAction[+].actionId = "ship-specimen"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "reconcile"
* action[=].title = "Reconcile the specimen with its order"
* action[=].description = "If the test request arrived electronically, the specimen is reconciled with it on the LIMS. If not, the request is transcribed onto the LIMS from the specimen and its paperwork; barcodes let reception scan rather than re-key the identifiers."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Laboratory reception (Order Filler)"
* action[=].relatedAction[+].actionId = "receive-specimen"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "accept-specimen"
* action[=].title = "Accept or reject the specimen (S43, S44)"
* action[=].description = "The laboratory accepts the specimen (S43) or rejects it (S44), sent on LAB-40."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "Laboratory reception (Specimen Event Informer)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "IHE SET LAB-40 specimen event"
* action[=].documentation[=].url = "https://www.ihe.net/uploadedFiles/Documents/PaLM/IHE_PaLM_Suppl_SET.pdf"
* action[=].relatedAction[+].actionId = "reconcile"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "track-specimen"
* action[=].title = "Track the specimen's progress"
* action[=].description = "The Specimen Event Tracker records each LAB-40 event, so anyone involved can see where the specimen is and what has happened to it."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Specimen Event Tracker"
* action[=].relatedAction[+].actionId = "accept-specimen"
* action[=].relatedAction[=].relationship = #after-end

// Signals and messages (Chapter 9). A signal an action emits is its HL7 Table 0003 specimen event
// (action.code), with the resource it changes (action.output). A message an action sends is the
// MessageDefinition it depends on. A named-event trigger is what an action waits for: a signal, or a
// message named by its MessageDefinition label. Both ends keep a copy in their own repository: the
// sender and the receiver of an order (LAB-1, LAB-35) persist the Order, and the laboratory that
// creates a report persists it, as does the receiver of a report (LAB-3, LAB-36). This is
// action.output ServiceRequest (the Order) or DiagnosticReport (the Report)
* action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S39
* action[1].code[=].text = "Specimen collected"
* action[1].output[+].type = #Specimen
* action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S41
* action[2].code[=].text = "Specimen departed"
* action[2].output[+].type = #Task
* action[3].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S42
* action[3].code[=].text = "Specimen arrived"
* action[3].output[+].type = #Task
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S43
* action[5].code[=].text = "Specimen accepted"
* action[5].output[+].type = #Specimen
* action[5].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#S44
* action[5].code[=].text = "Specimen rejected"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "S39 Specimen collected"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "S41 Specimen departed"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "S42 Specimen arrived"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "S43 Specimen accepted"
* action[6].trigger[+].type = #named-event
* action[6].trigger[=].name = "S44 Specimen rejected"
* action[0].output[+].type = #ServiceRequest

// O51 Task status signals: created when the order is placed, accepted or rejected when it is
// received (a choice: rejected stops the process), completed when the whole order is complete (the
// final report; an order may have several reports)
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#O51
* action[0].code[=].text = "Task created"
* action[0].output[+].type = #Task
