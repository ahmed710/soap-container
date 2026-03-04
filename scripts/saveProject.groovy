def projectName = "OracleWrapper-soapui-project"

def project = com.eviware.soapui.SoapUI.workspace.getProjectByName(projectName)

if (project == null) {
println "Project not found: " + projectName
} else {
project.save()
println "Project saved successfully"
}
