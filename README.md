## Summary
When we're not busy programming, the URBN Mobile Team loves discussing our favorite movies and making recommendations. To help us track our favorite films, we created an app using the IMDb API to display TMDb's top ranked films. However, we're busy and we need some help finishing the app by fixing bugs and adding some features.

## Getting Started
* Make sure you have access to a Mac running Xcode 26 (or higher)
* Create a new **private** repo in github with this project and give access to users provided for you by our recruiting team. 
* First commit to repo should be the repo AS IS (without any changes)
* Create a new branch called `coding_challenge_changes` and do all work in this branch
* Open your project with Xcode
* In the file `Globals.swift` you can see the TMDB API key
* Feel free to make as many commits as you want

## General Info
* Please do not add any 3rd party dependencies to the project. Otherwise the source may be modified as you see fit in order to complete the tasks.
* Do **not** use any AI for any work other then writing unit tests. Please only use Xcode without any AI functionality
* You must add unit tests for each task. You **may** use AI to write unit tests - in fact, we encourage it. You can use Xcode w/AI, Cursor or any other IDE
* All work for the List views should continue using UIKit, while the new Detail view must be built in SwiftUI.
* Feel free to leave comments in the code regarding the implementation and any suggestions you may have.
* We are unable to answer specific questions about the project tasks. If you have a general question please communicate with the recruiting coordinator.

## On Submission
* After you've completed the tasks below, Create a PR and please contact the recruiter to let them know the PR is ready to be reviewed

## Tasks 

1. Our movie list cells are a mess! Help us address the layout issues on these cells.
* Display the poster images in the correct aspect ratio
* Title and Rating should be pinned near the top of the cell
* Release year should be pinned at the bottom
* Address any constraint warnings as needed
* All work for this task must be done in UIKit
* Make sure all layout follows the User Interface Guidelines listed in the screenshot:

![redlines](Comps/redline.png)

2. We've noticed some laggy scrolling behavior on the main movie feed, make the required changes to improve performance. 

3. If the API or network fails, we don't have any way of letting the user know. Add error handling on the main view controller to inform the user.

4. Currently the movies are sorted by IMDb's Top Ranking but we'd like some other sorting options. Please enable the following sorting capabilities:
* Alphabetical by title
* By release year, newest first
* By release year, oldest first

Please ensure the current sorting method is indicated in the contextual menu

5. Push to a detail view of a specific movie when you tap on it in the list view.
  * The details should include a movie poster, the actors, the ratings, and a description
    * This is available via a different IMDB API endpoint
  * You will need to provide the networking support to retrieve the data
  * You will need to model the data coming back
  * You will need to create the view to display the data coming back
  * Feel free to add your own personal flair in this view.
  * Must be built in SwiftUI

6. (BONUS, not required) Provide a way to bookmark movies. You should be able to tell which movies are bookmarked in the list view.

