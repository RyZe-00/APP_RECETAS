import { Application } from "@hotwired/stimulus"
import 'bootstrap';
import '../stylesheets/application.scss';


const application = Application.start()

// Configure Stimulus development experience
application.debug = false
window.Stimulus   = application

export { application }
