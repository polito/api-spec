import "@typespec/http";
import "@typespec/openapi3";

import "../../common.tsp";

using Http;

namespace PolitoAPI;

@tag("Students")
@route("/students")
interface FacultyStudents {
  @get
  @route("/{studentId}/picture")
  @summary("Download student picture | Scarica la fotografia dello studente")
  @doc("Returns the student picture as a downloadable file when available. | Restituisce la fotografia dello studente come file scaricabile, se disponibile.")
  getStudentPicture(@path studentId: integer):
    | {
        @header contentType: "application/octet-stream";
        @body body: bytes;
      }
    | RedirectResponse
    | NotFoundResponse
    | BaseErrors;
}
