Using: https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets?view=aspnetcore-10.0&tabs=linux%2Cpowershell

# Enable secret storage
1. Secrets are project specific: initialize the user secrets file from the RCLCK menu, or on the CLI (this adds a UserSecretsId element to a PropertyGroup within the .csproj file).
	- ```dotnet user-secrets init```
2. Modify user secrets as desired. Note that the 'set' and 'remove' commands operate - implicitly or explicitly - relative to *the directory* in which the pertinent .csproj file is housed.
	- ```dotnet user-secrets set "YouTube:ApiKey" "abcd-1234"```
	- ```dotnet user-secrets set "YouTube:ApiKey" "abcd-1234" --project "~/repos/MyApp/MyApp"```
	- NB: the user-secrets command will flatten the JSON. It won't be a neatly indented document anymore.
3. Include necessary packages. In an ASP.NET project (web app), user secrets are registered by the builder by default. In other project types, you'll need ```dotnet add package Microsoft.Extensions.Configuration.UserSecrets```.
    - This provides the ```.AddUserSecrets``` configuration builder method.

# Use secrets
1. Reference as needed. You can retrieve user secrets from a configuration object by literal keypath (e.g. "YouTube:ApiKey"), or by section and key (e.g. configuration.GetSection("YouTube")["ApiKey"]), or with the Options Pattern for dependency injection.
