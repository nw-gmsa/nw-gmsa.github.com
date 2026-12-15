Instance:   SubContractedOrder
InstanceOf: PlanDefinition
Title:      "Sub-contracted Order (LAB-35 and LAB-36)"
Usage:      #definition

* name = "SubContractedOrder"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
Work sent to another laboratory: the laboratory that receives the order (the Requestor) sends the test,
or part of it, to another laboratory (the Subcontractor), as IHE Inter-Laboratory Workflow (ILW) LAB-35
and LAB-36. The Requestor's Filler Order Number becomes the sub-order's placer number; the Subcontractor
adds its own filler number and quotes both on its results. The Requestor reports to the Order Placer,
including the Subcontractor's results.
"""
* purpose = "Describes the process on the [Inter-Laboratory Workflow](ILW.html#sub-contract) page as a FHIR workflow definition."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Inter-Laboratory Workflow (ILW)"
* relatedArtifact[=].url = "https://nw-gmsa.github.io/en/ILW.html#sub-orders-lab-35-and-lab-36"
* relatedArtifact[+].type = #depends-on
* relatedArtifact[=].label = "Laboratory Order and Report (LAB-1 and LAB-3)"
* relatedArtifact[=].resource = Canonical(LaboratoryOrderAndReport)

// 1. LAB-1: the original order, to laboratory A
* action[+].id = "lab-1"
* action[=].title = "Laboratory Order (LAB-1)"
* action[=].description = "The Order Placer orders the test from laboratory A, which gives it its Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR or order comms)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)

// 2. Laboratory A may do part of the work itself
* action[+].id = "requestor-test"
* action[=].title = "Perform part of the test (optional)"
* action[=].description = "Laboratory A may perform part of the test itself before sub-contracting the rest."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].requiredBehavior = #could
* action[=].relatedAction[+].actionId = "lab-1"
* action[=].relatedAction[=].relationship = #after-end

// 3. LAB-35: the sub-order, to laboratory B
* action[+].id = "lab-35"
* action[=].title = "Sub-order (LAB-35)"
* action[=].description = """
Laboratory A sends the sub-order to laboratory B: a ServiceRequest with intent filler-order, based on the
original order, whose placer number is laboratory A's Filler Order Number. The specimen is shipped with
it, and laboratory B accepts or rejects the sub-order.
"""
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Sub-order message (O21)"
* action[=].documentation[=].resource = Canonical(laboratory-order)
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Acknowledgement"
* action[=].documentation[=].resource = Canonical(acknowledgement)
* action[=].relatedAction[+].actionId = "requestor-test"
* action[=].relatedAction[=].relationship = #after-end

// 4. Laboratory B performs the test and writes its report
* action[+].id = "subcontractor-test"
* action[=].title = "Perform the test and write the report"
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, laboratory B)"
* action[=].relatedAction[+].actionId = "lab-35"
* action[=].relatedAction[=].relationship = #after-end

// 5. LAB-36: the results, back to laboratory A
* action[+].id = "lab-36"
* action[=].title = "Sub-order results (LAB-36)"
* action[=].description = "Laboratory B returns its results to laboratory A, quoting laboratory A's number and its own."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Subcontractor (Order Filler, laboratory B)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Results message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "subcontractor-test"
* action[=].relatedAction[=].relationship = #after-end

// 6. LAB-3: laboratory A reports to the Order Placer
* action[+].id = "lab-3"
* action[=].title = "Laboratory Report (LAB-3)"
* action[=].description = "Laboratory A reports to the Order Placer in its own report, which includes laboratory B's results, quoting the Order Placer Number and its Filler Order Number."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Requestor (Order Filler, laboratory A)"
* action[=].documentation[+].type = #depends-on
* action[=].documentation[=].label = "Laboratory Report message (R01)"
* action[=].documentation[=].resource = Canonical(unsolicited-observation)
* action[=].relatedAction[+].actionId = "lab-36"
* action[=].relatedAction[=].relationship = #after-end

// 7. The Order Placer closes the loop
* action[+].id = "close-loop"
* action[=].title = "Close the loop"
* action[=].description = "The Order Placer matches the report to its own order. It deals only with laboratory A."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Order Placer (EPR)"
* action[=].relatedAction[+].actionId = "lab-3"
* action[=].relatedAction[=].relationship = #after-end
