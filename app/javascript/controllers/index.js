import { application } from "./application"

import AutosubmitController from "./autosubmit_controller"
import GeolocationController from "./geolocation_controller"
import MakeModelsController from "./make_models_controller"
import MapController from "./map_controller"
import RoleFieldsController from "./role_fields_controller"

application.register("autosubmit", AutosubmitController)
application.register("geolocation", GeolocationController)
application.register("make-models", MakeModelsController)
application.register("map", MapController)
application.register("role-fields", RoleFieldsController)
