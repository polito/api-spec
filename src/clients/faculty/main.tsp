import "@typespec/http";
import "@typespec/openapi";
import "@typespec/openapi3";

import "../../common.tsp";

// Common routes
import "../../routes/common/announcements.tsp";
import "../../routes/common/bookings.tsp";
import "../../routes/common/courses.tsp";
import "../../routes/common/emergencies.tsp";
import "../../routes/common/event-admissions.tsp";
import "../../routes/common/factotum.tsp";
import "../../routes/common/news.tsp";
import "../../routes/common/people.tsp";

// Faculty routes
import "../../routes/faculty/bookings.tsp";
import "../../routes/faculty/courses.tsp";
import "../../routes/faculty/exams.tsp";
import "../../routes/faculty/factotum.tsp";
import "../../routes/faculty/geography.tsp";
import "../../routes/faculty/profile.tsp";
import "../../routes/faculty/students.tsp";
import "../../routes/faculty/tickets.tsp";

import "./version.tsp";

using Http;
using OpenAPI;

@service(#{ title: "Polito Faculty API" })
@info(#{
  version: version,
  license: #{
    name: "CC BY-NC 4.0",
    url: "https://creativecommons.org/licenses/by-nc/4.0/",
  },
})
@server(
  "https://app.didattica.polito.it/mock/api",
  "Mock server (uses example data)"
)
@server(
  // Decorators are processed in reverse order, so this is the default
  "https://app.didattica.polito.it/api",
  "Production server"
)
@useAuth(BearerAuth)
namespace PolitoAPI;
