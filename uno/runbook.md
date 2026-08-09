From: https://platform.uno/docs/articles/external/workshops/simple-calc/modules/Getting%20Started/README.html

# Prepare the dev environment
1. Install the Uno Platform extension from the VSCode marketplace.
2. Install (and run) the uno-check dotnet tool, which performs automated checks to verify the Uno-readiness of your dev environment.
	- dotnet tool install --global Uno.Check
	- uno-check
		- NB: on the first pass (on Linux), the checkup had errors installing 'openjdk' and 'dotnetworkloads-10.0.101'. No manual resolution suggested.
3. Install the Uno Platform suite of dotnet project templates.
	- dotnet new install Uno.Templates
4. Acquaint yourself with project options. There are two technical choices to be made here: 'do we define our markup with XAML or C#?' and 'do we prefer MVM or MVUX as an architectural pattern?'
	- ```dotnet new unoapp -h``` lists all the command-line options (there are quite a few!)
		- For a complete copy of the help output, see dotnet-new-unoapp.help.txt
	- for a C#/MVUX project, ```dotnet new unoapp -preset blank -id cmgoodquist.simplecalculator -tfm net10.0 -markup csharp -presentation mvux -platforms desktop -toolkit true -theme material -theme-service -o SimpleCalculator```
		- '-preset' is a choice of either "blank" or "recommended" - "blank" entails the minimum necessary dependencies to target multiple platforms.
		- '-tfm' indicates the Target Framework Moniker, e.g. "net9.0" etc. (Prefer the latest LTS channel - see https://versionsof.net/core)
		- '-markup' indicates the markup language
		- '-presentation' indicates the presentation architecture
		- '-platforms' indicates the target platforms ("desktop" includes Linux)
		- '-toolkit' includes or excludes the Uno.Toolkit package for additional controls and helper classes
		- '-theme' allows you to choose from Material, Fluent, or Cupertino
			- NB: Material by google, Fluent by Microsoft, and Cupertino from Apple. See https://platform.uno/docs/articles/external/uno.themes/doc/themes-overview.html for details - at a glance, Cupertino looks like a user-friendly OS, Fluent looks like an enterprise-grade OS, and Material looks like a web app.
		- '-theme-service' when included, allow switching between Light, Dark, and System versions of the theme.
		- '-o' is the output directory.
			- NB: if no '-n' (name) is supplied, it defaults to the value for -o.
5. Optionally, trust .NET dev certificates.
	- ```dotnet dev-certs https --trust```

