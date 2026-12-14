function plan = buildfile()
%BUILDFILE Chart Examples build file.

% Copyright 2024-2026 The MathWorks, Inc.

% Define the build plan.
plan = buildplan( localfunctions() );

% Folders of interest.
prj = plan.RootFolder;
tests = fullfile( prj, "tbx", tbxname(), "tests" );
charts = fullfile( prj, "tbx", tbxname(), tbxname() );
doc = fullfile( prj, "tbx", tbxname() + "doc" );

% Set the package task to run by default.
plan.DefaultTasks = "package";

% Add the clean task.
plan("clean") = matlab.buildtool.tasks.CleanTask();

% Add the check task group.
plan("check:code") = matlab.buildtool.tasks.CodeIssuesTask( prj, ...
    "IncludeSubfolders", true, ...
    "Configuration", "factory", ...
    "Description", ...
    "Assert that there are no code issues in the project.", ...
    "ErrorThreshold", 0, ...
    "WarningThreshold", 0, ...
    "InfoThreshold", 0 );

plan("check:project") = matlab.buildtool.Task( ...
    "Description", "Run MATLAB project checks.", ...
    "Actions", @checkProject, ...
    "Inputs", prj );

plan("check:version") = matlab.buildtool.Task( ...
    "Description", "Check Contents.m and matlab.toml versions match.", ...
    "Actions", @checkVersion );

% Add a test task to run the unit tests for the project. Generate and save
% a coverage report.
plan("test") = matlab.buildtool.tasks.TestTask( tests, ...
    "Dependencies", "check", ...
    "Strict", true, ...
    "RunOnlyImpactedTests", true, ...
    "Description", "Assert that all impacted tests " + ...
    "across the project pass.", ...
    "SourceFiles", charts, ...
    "TestResults", ".buildtool/test-results.xml", ...
    "CodeCoverageResults", ".buildtool/coverage.xml" );

% The doc task depends on the test task.
plan("doc").Dependencies = "test";

% Skip the doc task if the documentation files are up to date.
plan("doc").Inputs = [doc; charts; tests];
plan("doc").Outputs = [
    fullfile( doc, "**", "*.html" );
    fullfile( doc, "*.xml" );
    fullfile( doc, "resources" );
    fullfile( doc, "helpsearch-v*" )];

% Add the package task.
plan("package") = matlab.buildtool.tasks.PackageTask( ...
    "Chart_Examples", ...
    "Dependencies", "doc" );
plan("package").Actions(end+1) = @versionPackage;

% Recheck the release tag on every package build.
plan("package").DisableIncremental = true;
plan("package").DisableOutputCache = true;

end % buildfile

function name = tbxname()
%TBXNAME Toolbox short name.

name = "charts";

end % tbxname

function [versionName, versionString] = toolboxVersion()
%TOOLBOXVERSION Read the toolbox name and version from Contents.m.

v = ver( tbxname() );
versionName = v(1).Name;
versionString = v(1).Version;

end % toolboxVersion

function checkProject( ~ )
% Check the source code and project for any issues.

% Update the project dependencies.
prj = currentProject();
prj.updateDependencies()

% Run the checks.
checkResults = table( prj.runChecks() );

% Log any failed checks.
passed = checkResults.Passed;
notPassed = ~passed;
if any( notPassed )
    disp( checkResults(notPassed, :) )
else
    fprintf( "** All project checks passed.\n\n" )
end % if

% Check that all checks have passed.
assert( all( passed ), "buildfile:ProjectIssue", ...
    "At least one project check has failed. " + ...
    "Resolve the failures shown above to continue." )

end % checkProject

function docTask( context )
% Build the documentation.

% Generate the chart reference pages.
docFolder = context.Task.Inputs(1).Path;
generatedMarkdownFiles = generateChartReferencePages();

% Generate the HTML documentation.
markdownInfo = dir( fullfile( docFolder, "**", "*.md" ) );
markdownFiles = fullfile( string( {markdownInfo.folder} ), ...
    string( {markdownInfo.name} ) ).';
task = DocMakerTask( markdownFiles, ...
    "Theme", "light", ...
    "FigureSize", [600, 400], ...
    "FigureTheme", "light" );
task.buildDoc()

% Ensure the markdown files are in the project.
addGeneratedFilesToProject( generatedMarkdownFiles )

end % docTask

function addGeneratedFilesToProject( files )
%ADDGENERATEDFILESTOPROJECT Add generated files to the current project.

arguments ( Input )
    files(1, :) string
end % arguments ( Input )

prj = currentProject();
projectFiles = string( {prj.Files.Path} );
for file = files
    if isfile( file ) && ~any( projectFiles == file )
        addFile( prj, file );
    end % if
end % for

end % addGeneratedFilesToProject

function checkVersion( ~ )
%CHECKVERSION Ensure Contents.m and matlab.toml versions match.

[versionName, versionString] = toolboxVersion();

% Check package version for consistency.
toml = string( splitlines( fileread( "matlab.toml" ) ) );
versionLine = toml(startsWith( toml, "version = " ));
tomlVersion = strip( extractAfter( versionLine, "version = " ), ...
    "both", """" );
assert( versionString == tomlVersion, ...
    "buildfile:checkVersion:VersionPackageMismatch", ...
    "%s version %s (from Contents.m) does not " + ...
    "match the package version %s (in matlab.toml).", ...
    versionName, versionString, tomlVersion )

end % checkVersion

function versionPackage( ~ )
%VERSIONPACKAGE Ensure the package version matches the release tag.

% Check version and tag compatibility for release.
if strcmp( getenv( "GITHUB_ACTIONS" ), "true" )
    [versionName, versionString] = toolboxVersion();
    ref = string( getenv( "GITHUB_REF" ) );
    gitTagNumber = extractAfter( ref, "refs/tags/v" );
    assert( versionString == gitTagNumber, ...
        "buildfile:versionPackage:VersionTagMismatch", ...
        "%s package version %s (from Contents.m) does not " + ...
        "match the current Git tag number (%s).", ...
        versionName, versionString, gitTagNumber )
end % if

end % versionPackage
