From: https://platform.uno/docs/articles/external/workshops/simple-calc/modules/Getting%20Started/README.html

# Prepare the dev environment
1. Install the Uno Platform extension from the VSCode marketplace.
2. Install Linux-specific prerequisite packages.
	- ```sudo apt update && sudo apt upgrade```
	- The docs suggest: ```sudo apt install libgtk-3-dev mesa-utils libgl1-mesa-glx ttf-mscorefonts-installer```. However, libgl1-mesa-glx yields an error ('has no installation candidate'). Per Stackoverflow (https://askubuntu.com/questions/1489226/ubuntu-23-10-missing-packages-libgl1-mesa-and-libgl1-mesa-glx-when-installing-zo and https://askubuntu.com/questions/1517352/issues-installing-libgl1-mesa-glx), which lead back to kubuntuforums.net (https://www.kubuntuforums.net/forum/currently-supported-releases/kubuntu-23-10-mantic-minotaur/software-support-bg/675887-package-libgl1-mesa-glx-has-no-installation-candidate-can-not-install-this-package), the package isn't in and of itself necessary: install libgl1 and libglx-mesa0 for the same behavior, instead.
		- ```sudo apt install libgtk-3-dev mesa-utils libgl1 libglx-mesa0 ttf-mscorefonts-installer```
		- NB: as a last-ditch effort, the links above do also lead to direct downloads for libgl1-mesa-glx.
3. Install (and run) the uno-check dotnet tool, which performs automated checks to verify the Uno-readiness of your dev environment.
	- dotnet tool install --global Uno.Check
	- uno-check
		- NB: on the first pass (on Linux), the checkup had errors installing 'openjdk' and 'dotnetworkloads-10.0.101'. No manual resolution suggested.
4. Install the Uno Platform suite of dotnet project templates.
	- dotnet new install Uno.Templates
5. Acquaint yourself with project options. There are two technical choices to be made here: 'do we define our markup with XAML or C#?' and 'do we prefer MVM or MVUX as an architectural pattern?'
	- ```dotnet new unoapp -h``` lists all the command-line options (there are quite a few!)
		- For a complete copy of the help output, see dotnet-new-unoapp.help.txt
	- for a C#/MVUX project, ```dotnet new unoapp -preset blank -id cmgoodquist.simplecalculator -tfm net10.0 -markup csharp -presentation mvux -platforms desktop -toolkit -di -config -theme material -theme-service -o SimpleCalculator```
		- '-preset' is a choice of either "blank" or "recommended" - "blank" entails the minimum necessary dependencies to target multiple platforms.
		- '-tfm' indicates the Target Framework Moniker, e.g. "net9.0" etc. (Prefer the latest LTS channel - see https://versionsof.net/core)
		- '-markup' indicates the markup language
		- '-presentation' indicates the presentation architecture
		- '-platforms' indicates the target platforms ("desktop" includes Linux)
		- '-toolkit' includes or excludes the Uno.Toolkit package for additional controls and helper classes
		- '-di' scaffolds app startup with service registration for dependency injection
		- '-config' scaffolds app startup with a configurationBuilder for runtime appSettings
		    - NB: the 'config' flag alone doesn't appear to make a meaningful difference: 'config' also requires 'di'
		- '-theme' allows you to choose from Material, Fluent, or Cupertino
			- NB: Material by google, Fluent by Microsoft, and Cupertino from Apple. See https://platform.uno/docs/articles/external/uno.themes/doc/themes-overview.html for details - at a glance, Cupertino looks like a user-friendly OS, Fluent looks like an enterprise-grade OS, and Material looks like a web app.
		- '-theme-service' when included, allow switching between Light, Dark, and System versions of the theme.
		- '-o' is the output directory.
			- NB: if no '-n' (name) is supplied, it defaults to the value for -o.
	- NB: Per the docs (https://platform.uno/docs/articles/guides/how-to-add-uno-to-an-existing-solution.html), Uno Platform templates are solution templates - there is no support (as of 6.0) for adding an Uno project to an existing solution. The workaround is manual; see the docs linked above.
6. Several of these flags represent Uno features. When you create a project, you configure it with a number of "features" (e.g. 'Navigation,' 'SkiaRenderer,' 'MVUX', 'Configuration') related to bespoke capabilities of the framework.
	- NB: One of these features is 'Serialization' - it is *not necessary* for straightforward use cases. Per the docs (https://platform.uno/docs/articles/external/uno.extensions/doc/Learn/Serialization/HowTo-Serialization.html), the targeted use case is source generation (as opposed to serialization by reflection) to improve performance in high-volume scenarios.
		- Injecting ISerializer (and calling services.ConfigureJsonSerializationOptions as needed) works as usual either way.
	- NB: features can be added later, by directly inserting them into your csproj file, although this won't automagically scaffold the same code including them in the 'dotnet new' command would have.
7. Optionally, trust .NET dev certificates.
	- ```dotnet dev-certs https --trust```

# Run your project
1. Hot reload is only available through an Uno login (although it is available even through the free tier), and there's an edge case where the VSC Uno plugin won't even afford you the ability to *attempt* a login: if you haven't opened VSC at the solution root. That's it. That's the whole issue.
	- NB: loading a suite of projects from higher in the directory hierarchy will also flatten otherwise visually nested files (e.g. *.csproj > *.user.csproj, appsettings.json > appsettings.development.json). There are some benefits to opening a single solution per VSC instance!
	- Regardless, to disable hot reload as desired: ```MainWindow.UseStudio(showHotRealoadIndicator: false);```
2. Optionally, configure the Uno.Resizetizer image utility.
	- ```dotnet package add Uno.Resizetizer --project <path-to-csproj>```
	- Update the cpsroj file with an itemgroup to automatically build image assets. NB: per https://platform.uno/docs/articles/features/working-with-assets.html, you can use a wide variety of image types as 'Content' assets, but only SVG or PNG can be used with the 'resizetizer,' (UnoImage build step) which allows you to scale images at will. Also note that the resizetizer always yields a PNG, regardless of whether the input is SVG or PNG.
	```
	<ItemGroup>
		<UnoImage Include="Assets\Images\*" />
	</ItemGroup>
	```
		- NB: to include only a specific file, just set the Include path to that file.
		- NB: in Uno, the image source must usually be relative to the app package, e.g. "ms-appx:///Assets/Images/logo.png". Files not relative to the app package may be pointing to an arbitrary path!
3. Build the project (with ```dotnet build --project <path-to-csproj>```).
	- NB: there's a *very important caveat* regarding dependencies: if you don't explicitly specify a --project when you install a nuget package, it's installed to the 'head' in which you're working (the csproj file in your directory). If you're working at the solution root, it's still added to your central Directory.Packages.props file, but it's not added to any head at all! If it's not also in the pertinent .csproj file, you simply won't have access to that package in that project.
	- NB: with Central Package Management enabled (that's what the Directory.Packages.props file implies), PackageReferences in your .csproj files must never include a version. (This would yield an error.)
4. Run the project (with ```dotnet run --project <path-to-csproj> --framework <framework>```).
		- NB: <framework> is not the TFM, it is one of the designated frameworks in the <TargetFramework> element [of an SDK-style csproj file]. E.g. 'net10.0-desktop', the combination a .NET 10 project targeting the 'desktop' platform (see ```dotnet new unoapp``` explanation above) yields.

# Dive into Uno concepts (including MVUX architecture specifically)
1. Be aware that, as noted elsewhere, many Uno components are reimplementations of UWP/WinUI components - Microsoft documentation in these cases is very much your friend! Uno's documented in breadth, but not so much in depth; their component docs will frequently redirect to the MS version, which can be treated as canonical.
2. Understand the basic architecture. See https://platform.uno/docs/articles/external/uno.extensions/doc/Overview/Reactive/overview.html. Some key MVUX takeaways:
	- A 'model' represents application state. Application state is not edited: it is immutable, re-instantiated every time with new properties whenever the user submits a change. For this reason, Uno leans on ```record``` types, and in particular, records using the '```with``` expression. (See https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/operators/with-expression).
		- NB: The chief advantages of immutable data objects, apparently, are that they enable easy object equality comparisons, and eliminate the need to raise change notifications.
	- There's no real 'viewmodel' in MVUX - what MVUX calls a model, an MVVM might call a viewmodel. But the 'eXtended' part of the acronym does entail proxy classes that handle state change metadata (e.g. asynchronous progress and completion states), and these proxy classes are suffixed with 'ViewModel' by convention. The View itself will bind to these proxy ViewModels.
		- NB: ViewModel classes are auto-generated on compile; Uno's code-generation engine picks up partial classes named 'SomethingModel' and generates 'SomethingViewModel' when you build the project.
		- NB: inspect generated classes by going to definition (from the context menu or via F12) or using the navigate-to shortcut (CTRL+T). You can find the file manually in Visual Studio (via Dependencies -> Analyzers -> Uno.Extensions.Reactive.Generator -> etc.), but I'm not sure you can do that in VSC.
3. Understand viewmodel binding. See https://platform.uno/docs/articles/external/uno.extensions/doc/Reference/Markup/Binding101.html. Some key binding takeaways:
	- Bind to state: properties of type IState<T>. That's exactly what it sounds like - the current state of the data.
		. NB: Your options for stateful properties are State or Feed; a feed is simply data coming from a service. It differs from state in that you can't establish a two-way binding to it: it only flows in one direction.
	- Bind a view to a model via the proxy of a generated viewmodel and *within a datacontext*. Although direct reference to a viewmodel object is possible (```viewModel.MyProperty```) it's never useful: the context is stateless, the model's always null. What you want is a binding *expression* - an update instruction - e.g.: ```() => viewModel.MyProperty```.
	- Your binding expression is intended *only* to establish a databinding - if you try to add a presentation-oriented conversion in the the binding expression, the Uno.UI.DataBinding.BindingPropertyHelper will yield an error. Either add your conversion explicitly, or use the two-parameter property binding shorthand.
		- ```.Text(_ => _.Binding(() => viewModel.IsEnabled).Convert(isEnabled => $"Is enabled? {isEnabled}"))```
		- ```.Text(() => viewModel.isEnabled, isEnabled => $"Is enabled? {isEnabled}")```
		- NB: this is also how to bind to nested properties. Consider an IState<Person> binding where ```.Text(() => viewModel.Person, person => person.Name)```, as opposed to ```.Text(() => viewModel.Person.Name)```: in the latter example, you're not binding to state. The person is the state.
	- NB: there are main more cool binding features available - binding to sources other than your ViewModel and nested DataContexts, to name two - so see https://platform.uno/docs/articles/external/uno.extensions/doc/Learn/Markup/Binding101.html for more.
	- NB: one important quirk: per https://learn.microsoft.com/en-us/dotnet/api/system.windows.data.binding.updatesourcetrigger?view=windowsdesktop-10.0, the UpdateSourceTrigger (the event that triggers an update on an input component) is, by default, PropertyChanged. Unless you're dealing with a TextBox! Then it's LostFocus. So, in that case, you'll need to set it manually on the binding.
4. Understand layouts. There are a number of options, many situationally critical - e.g. WrapGrid, Canvas, ScrollViewer - but the two I see as the most likely general-use cornerstones are StackPanel (or AutoLayout) and Grid.
	- StackPanels are what they sound like: configure them with a vertical or horizontal Orientation.
		- NB: as far as I know, there's no innate property to get the StackPanel flex-like behavior; specify dimensions explicitly.
	- AutoLayout is the StackPanel's older sibling: same basic idea (arrange children along a single axis), but with greater customizability.
		- NB: AutoLayout permits both .PrimaryAxisAlignment and .Vertical- or .HorizontalAlignment. There seems to me to be some overlap between .PrimaryAxisAlignment (which aligns relative to the component's .Orientation) and the others - but there are differences! The two examples below, for example, yield different behaviors.
			- ```.PrimaryAxisAlignment(AutoLayoutAlignment.Center).VerticalAlignment(VerticalAlignment.Stretch).HorizontalAlignment(HorizontalAlignment.Center)```
				- Vertically aligns its children, centers them on both axes.
			- ```.Orientation(Orientation.Vertical).VerticalAlignment(VerticalAlignment.Stretch).HorizontalAlignment(HorizontalAlignment.Center)```
				- Vertically aligns its children, centers them horizontally.
	- Grids are also what they sound like - with the caveat that many Uno components, Grid included, owe a great deal to UWP/WinUI, and a WinUI Grid is much more powerful than I realized.
		- ColumnDefinitions and RowDefinitions characterize the shape of the grid. Number of entries in the definition (e.g. "*, *, *" has three entries) declares the number of elements in the axis, and the value of those entries declares their size.
			- There are three ways to define the size of an axis: with the 'auto' keyword, an integer, or '<integer>?\*' (proportional sizing, a.k.a. star sizing). Plain integers are explicit sizing, 'auto' fits to content, and star sizing calculates after auto elements to get a proportional amount of the remaining width. That proportion is relative to all star sizing declarations: "\*, 2*, 2*" implies "one unit, two units, two units," so that element one would be half the widths of two and three.
		- Child elements can specify their column and row - and their column- or rowSpan (their size in columns or rows).
	- NB: a Grid's alignment controls how an element uses the size of its layout slot. There are the usual suspects - Center, Left, etc. - but, for this reason, there's also the Stretch option. ```HorizontalAlignment(HorizontalAlignment.Stretch)``` means that this element will use the full width of the layout slot; a traditional alignment would mean the element eats only as much space as its content requires.
5. Understand Uno's DI conventions. The tutorials vary in their usage of ```this.DataContext<MainViewModel>(...)``` and ```this.DataContext(new MainViewModel(), ...)```, but the two are not interchangeable: supplying a MainViewModel as an argument does actually instantiate such an object, so the page builder callback will resolve immediately against a concrete object. The generic parameter, on the other hand, is just a tool for strong typing - instantiation has to happen elsewhere in the dependency hierarchy! The obvious easy fix is to inject MainViewModel to MainPage - but then we have to handle MainPage construction, and so on. The convention is to sidestep this whole can of works with route registration in Uno's Navigation feature: you map a viewmodel to a page, and the nav engine automagically injects the viewmodel when the user navigates to the page.
	
# Bear in mind special presentation elements
1. SafeArea. From the docs (https://platform.uno/docs/articles/external/uno.toolkit.ui/doc/controls/SafeArea.html): "... overrides Padding or Margin properties of its child to ensure that it's always within the ApplicationView.VisibleBounds rectangle." The point is to ensure that visibility-sensitive content (readable text or interactive controls) won't be undermined by status bars, rounded corners, screen notches, etc.
