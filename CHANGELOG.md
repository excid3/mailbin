### Unreleased

### 1.3.0

* Remove the locale switcher from the message page; stored emails cannot be re-rendered in another locale
* Return 404 instead of raising NoMethodError when a message part is missing
* Keep Bcc recipients in stored emails so they show on the message page
* Open links in HTML emails in a new tab instead of inside the message frame

### 1.2.2

* Fix NameError for Mail when opening a message in a fresh process #124

### 1.2.1

* Make the message view compatible with Herb in Rails 8.2 #109

### 1.2.0

* Add download button for EML files

### 1.1.2

* Add To and From columns to email index
* Use rfc822 for date headers
* Increase font size

### 1.1.1

* Fix rgb colors by using commas instead of spaces #89

### 1.1.0

* Add `Mailbin.storage_location` config for customizing location where emails are stored

### 1.0.0

* Official release

### 0.1.1

* Use a separate Importmap from the Rails application
* Add some styling
* Update gemspec to point to github

### 0.1.0

* Initial release
