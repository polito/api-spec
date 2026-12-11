import "@typespec/http";
import "@typespec/openapi3";

import "../../common.tsp";
import "../../models/guide.tsp";
import "../../models/places.tsp";
import "../../models/symbol.tsp";

import "../../examples/common/courses.tsp";

using Http;
using OpenAPI;

namespace PolitoAPI;

model RelatedVirtualClassroom {
  @example(150157)
  id: integer;

  @example("Lecture 1")
  title: string;
}

model Lecture {
  id: numeric;
  startsAt: utcDateTime;
  endsAt: utcDateTime;
  type: string;
  virtualClassrooms: RelatedVirtualClassroom[];
  description: string | null;
  courseId: integer;
  courseName: string;

  @example(150157)
  teacherId: integer;

  place: PlaceRef;
}

model CourseModuleEdition {
  @example("2021")
  year: string;

  @example("Fisica II")
  name: string;

  @example(244577)
  id: integer;
}

enum CourseEnrollmentRole {
  /** A student enrolled in the course, in personal study plan */
  student: "student",

  /** A user who can access the course content, not in the personal study plan */
  viewer: "viewer",

  /** A user who is the teacher of the course */
  teacher: "teacher",

  /** A user who is a collaborator in the course */
  collaborator: "collaborator",
}

enum CourseNoticeStatus {
  visible: "visible",
  draft: "draft",
  expired: "expired",
}

@example(_ex_course_module)
model CourseModule {
  /** The identifier for the current instance of this course.
   * If null this is not a teaching (such as thesis), it won't have a course page */
  @example(258674)
  id: integer | null;

  @example("01NYHOV")
  shortcode: string;

  @example("System and device programming")
  name: string;

  /** The semester(s) this course belongs to */
  @example("2-2")
  teachingPeriod: string;

  /** Teacher of this course instance, if available. | Docente di questa istanza dell'insegnamento, se disponibile. */
  teacher: PersonRef | null;

  /** Alphabetical surname range assigned to this course instance, if available. | Intervallo alfabetico dei cognomi assegnato a questa istanza dell'insegnamento, se disponibile. */
  @example("AAA-ZZZ")
  surnameRange: string | null;

  /** Instance number assigned to the course (num_cor), if available. | Numero di istanza dell'insegnamento (num_cor), se disponibile. */
  @example(0)
  courseInstanceId: integer | null;

  @example(false)
  isOverBooking: boolean;

  /**
   * Defines the course type and whether the course page should be opened
   * when no instructor is assigned to the course.
   */
  @example("I")
  category: string;

  /** Type of enrollment of the user for this course */
  @example(CourseEnrollmentRole.student)
  enrollmentRole: CourseEnrollmentRole;

  @example("2022")
  year: string;

  /** Custom icon, color and label (acronym) chosen by the user for this course. `null` if never set */
  @example(#{ color: "#2563EB", icon: "faCode", label: "SDP" })
  style: Symbol<string> | null;
}

model CourseModuleOverview extends CourseModule {
  /** Previous editions of this course that were part of the student's PSP */
  @example(#[#{ id: 244577, name: "Fisica I", year: "2021" }])
  previousEditions: CourseModuleEdition[];
}

model CourseOverview extends CourseModuleOverview {
  @example(10)
  cfu: integer;

  modules: CourseModuleOverview[] | null;
}

enum CourseStaffRole {
  teacher: "teacher",
  collaborator: "collaborator",
}

model CourseV2 extends CourseModule {
  /** Course name; for a module, this is the module name. | Nome dell'insegnamento; se si tratta di un modulo, è il nome del modulo. */
  name: string;

  /** Name of the full course, present when this course is a module. | Nome dell'insegnamento completo, presente se questo insegnamento è un modulo. */
  parentName?: string;

  @example(10)
  cfu: integer;

  links: {
    @example("https://docs.google.com/document/d/13hpWEDQxziSkhSU0PuqxMXntqZYp3ffDKZ2-umQ7Ywo/edit?usp=sharing")
    url: string;

    @example("Calendario settimanale dei contenuti del corso")
    description?: string;
  }[];
  moodleCourses: {
    @example("Analisi Matematica I")
    name?: string;

    @example("645376")
    id?: string;
  }[] | null;

  @example(#[#{ id: 244577, name: "Fisica I", year: "2021" }])
  vcPreviousYears: CourseModuleEdition[];

  /** Other editions/courses to be included in virtual classrooms */
  vcOtherCourses: {
    ...CourseModuleEdition;
  }[];

  notifications: {
    @example(true)
    notices: boolean;

    @example(true)
    files: boolean;

    @example(true)
    lectures: boolean;
  };
  staff: {
    role: CourseStaffRole;

    @example(244577)
    id: numeric;

    /** Display name of the staff member. | Nome visualizzato del membro dello staff. */
    @example("Mario Rossi")
    name: string;
  }[];
}

@example(_ex_course_directory)
model CourseDirectory {
  id: string;
  name: string;
  files: CourseDirectoryContent;
  type: "directory";
}

@example(_ex_course_file_overview)
model CourseFileOverview {
  @example("33352562")
  id: string;

  @example("Laboratori")
  name: string;

  @example(305)
  sizeInKiloBytes: integer;

  @example("application/x-zip-compressed")
  mimeType: string;

  @example(utcDateTime.fromISO("2022-08-31T14:00:00Z"))
  createdAt: utcDateTime;

  type: "file";

  @example("deadbeefcafebabe0000000000000000")
  checksum: string;
}

@oneOf
@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
union CourseDirectoryEntry {
  directory: CourseDirectory,
  file: CourseFileOverview,
}

model CourseDirectoryContent is CourseDirectoryEntry[];

model VideoLecture {
  id: integer;
  title: string;
  teacherId: integer;
  abstract: string;
  coverUrl: string;
  videoUrl: string;
  audioUrl: string;
  createdAt: utcDateTime;
  duration: string;
}

model VirtualClassroomBase {
  id: integer;
  title: string;
  createdAt: utcDateTime;
  teacherId: integer;
}

model VirtualClassroomRecording extends VirtualClassroomBase {
  coverUrl: string | null;
  videoUrl: string;
  duration: string;
  type: "recording";
}

model VirtualClassroomLive extends VirtualClassroomBase {
  meetingId?: string;
  type: "live";
}

@discriminated(#{ envelope: "none", discriminatorPropertyName: "type" })
union VirtualClassroom {
  live: VirtualClassroomLive,
  recording: VirtualClassroomRecording,
}

@route("/v2/courses")
@tag("Courses")
interface CoursesV2 {
  @get
  @summary("List courses | Elenca corsi")
  @opExample(_ex_courses_list)
  getCourses(): OkDataResponse<CourseOverview[]> | BaseErrors;

  @route("/{courseId}")
  @get
  @summary("Show course | Mostra corso")
  @opExample(_ex_course_v2_detail)
  getCourse(@path courseId: integer): OkDataResponse<CourseV2> | BaseErrors;
}

model CourseAssignment {
  @example(947503)
  id: integer;

  @example("laboratorio 3")
  description: string;

  @example("application/x-zip-compressed")
  mimeType: string;

  @example("lab_03.zip")
  filename: string;

  @example(utcDateTime.fromISO("2022-09-02T14:00:00Z"))
  uploadedAt: utcDateTime;

  deletedAt: utcDateTime | null;

  @example("https://file.didattica.polito.it/down/ELABORATI_PRE/1003948/S290683/6791f0016c78599138828211522fa84d/62cebc94")
  url: string;

  @example(305)
  sizeInKiloBytes: integer;
}

model CourseNotice {
  @example(360724)
  id: integer;

  /** Publication date displayed to the user, supplied by the server:
   * visibleFrom when set, otherwise the notice creation timestamp.
   * Data di pubblicazione mostrata all'utente, fornita dal server:
   * visibleFrom se valorizzato, altrimenti il timestamp di creazione dell'avviso.
   */
  @example(utcDateTime.fromISO("2022-07-03T14:00:00Z"))
  publishedAt: utcDateTime;

  /** End of visibility in UTC; null means no upper bound. | Fine della visibilità in UTC; null indica nessun limite superiore. */
  visibleUntil: utcDateTime | null;

  @example("<p>Conferma spostamento orario esame:</p><p><b>Ore 15</b></p>")
  content: string;

  @example(CourseNoticeStatus.visible)
  status: CourseNoticeStatus;
}

model CourseStylePreferencesPatch {
  /** Six-digit hexadecimal color in #RRGGBB format. | Colore esadecimale a sei cifre nel formato #RRGGBB. */
  @pattern("^#[0-9A-Fa-f]{6}$")
  @example("#2563EB")
  color?: string;

  @example("faCode")
  icon?: string | null;

  /** Short course label (acronym). | Etichetta breve dell'insegnamento (acronimo). */
  @example("SDP")
  label?: string | null;
}

model CoursePreferencesRequest {
  notifications?: {
    @example(true)
    notices?: boolean;

    @example(true)
    files?: boolean;

    @example(true)
    lectures?: boolean;
  };

  /** Custom icon, color and label for the course. | Icona, colore ed etichetta personalizzati per l'insegnamento. */
  @example(#{ color: "#2563EB", icon: "faCode", label: "SDP" })
  style?: CourseStylePreferencesPatch;
}

@tag("Courses")
@route("/courses")
interface Courses {
  @route("/{courseId}/files")
  @get
  @summary("List files | Elenca file")
  @opExample(_ex_getCourseFiles_resp)
  getCourseFiles(
    @path courseId: integer,
  ): OkDataResponse<CourseDirectoryContent> | BaseErrors;

  @route("/{courseId}/files/{fileId}")
  @get
  @summary("Download file | Scarica file")
  getCourseFile(@path courseId: integer, @path fileId: string):
    | OkResponse
    | RedirectResponse
    | NotFoundResponse
    | BaseErrors;

  @route("/{courseId}/guide")
  @get
  @summary("Show guide | Mostra guida")
  @opExample(_ex_getCourseGuide_resp)
  getCourseGuide(
    @path courseId: integer,
  ): OkDataResponse<GuideSection[]> | BaseErrors;

  @route("/{courseId}/notices")
  @get
  @summary("List notices | Elenca avvisi")
  @opExample(_ex_getCourseNotices_resp)
  getCourseNotices(
    @path courseId: integer,
  ): OkDataResponse<CourseNotice[]> | BaseErrors;

  @route("/{courseId}/virtual-classrooms")
  @get
  @summary("List virtual classrooms | Elenca virtual classroom")
  @opExample(_ex_getCourseVirtualClassrooms_resp)
  getCourseVirtualClassrooms(
    @path courseId: integer,

    /** Filter virtual classrooms by their live status */
    @query live?: boolean,
  ): OkDataResponse<VirtualClassroom[]> | BaseErrors;

  @route("/{courseId}/videolectures")
  @get
  @summary("List videolectures | Elenca videolezioni")
  getCourseVideolectures(
    @path courseId: integer,
  ): OkDataResponse<VideoLecture[]> | BaseErrors;

  @route("/{courseId}/nextLecture")
  @get
  @summary("Get next lecture | Ottieni prossima lezione")
  @opExample(_ex_getNextLecture_resp)
  getNextLecture(@path courseId: integer): OkDataResponse<Lecture> | BaseErrors;

  @route("/{courseId}/preferences")
  @patch(#{ implicitOptionality: false })
  @summary("Update course preferences | Aggiorna preferenze del corso")
  @opExample(_ex_updateCourseNotifications_req)
  @opExample(_ex_updateCourseStyle_req)
  updateCoursePreferences(
    @path courseId: integer,
    @body body: CoursePreferencesRequest,
  ): NoContentResponse | BaseErrors;
}

@tag("Lectures")
@route("/lectures")
interface Lectures {
  @get
  @summary("List lectures | Elenca lezioni")
  @opExample(_ex_getLectures_resp)
  getLectures(
    /** First day - defaults to 7 days before today */
    @query fromDate?: plainDate,

    /** Last day - defaults to 7 days after today */
    @query toDate?: plainDate,

    /** Only include lectures belonging to these courses */
    @query(#{ explode: true }) `courseIds[]`?: numeric[],
  ): OkDataResponse<Lecture[]> | BaseErrors;
}
