import "@typespec/http";

using Http;

namespace PolitoAPI;

/* MODELS */

model IdLabel<TId extends string | numeric = string | numeric> {
  id: TId;
  label: string;
}

model PersonRef {
  /** Person's ID number (matricola). | Matricola della persona. */
  @example(2893)
  id: integer;

  /** Person's full name. | Nome completo della persona. */
  @example("Stefano Quer")
  name: string;
}

/* UTILS */

@error
model ErrorResponse {
  code?: integer;
  message?: string;
}

// Reusable response aliases
alias OkResponse<T = null> = {
  @statusCode statusCode: 200;
  @body body: T;
};

alias CreatedResponse<T = null> = {
  @statusCode statusCode: 201;
  @body body: T;
};

alias NoContentResponse = {
  @statusCode statusCode: 204;
};

alias AcceptedResponse = {
  @statusCode statusCode: 202;
  @body body: {
    message?: string;
  };
};

alias RedirectResponse = {
  @statusCode statusCode: 302;
};

alias BadRequest = {
  @statusCode statusCode: 400;
  @body body: ErrorResponse;
};

alias NotAuthorized = {
  @statusCode statusCode: 401;
  @body body: ErrorResponse;
};

alias NotFound = {
  @statusCode statusCode: 404;
  @body body: ErrorResponse;
};

alias ServerError = {
  @statusCode statusCode: 500;
  @body body: ErrorResponse;
};

alias OkDataResponse<T> = OkResponse<{
  data: T;
}>;

alias OkDataCreatedResponse<T> = CreatedResponse<{
  data: T;
}>;

alias BaseErrors = BadRequest | ServerError;
