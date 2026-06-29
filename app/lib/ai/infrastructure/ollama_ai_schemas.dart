const triageResultSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>['schema_version', 'items'],
  'properties': <String, Object?>{
    'schema_version': <String, Object?>{'const': '1.0'},
    'items': <String, Object?>{
      'type': 'array',
      'minItems': 0,
      'maxItems': 7,
      'items': <String, Object?>{
        'type': 'object',
        'additionalProperties': false,
        'required': <Object?>[
          'thread_id',
          'title',
          'why_it_matters',
          'deadline_or_consequence',
          'recommended_action',
          'evidence_message_ids',
          'uncertainties',
          'confidence',
        ],
        'properties': <String, Object?>{
          'thread_id': <String, Object?>{'type': 'string', 'minLength': 1},
          'title': <String, Object?>{'type': 'string', 'minLength': 1},
          'why_it_matters': <String, Object?>{'type': 'string', 'minLength': 1},
          'deadline_or_consequence': temporalClaimSchema,
          'recommended_action': <String, Object?>{
            'type': 'string',
            'minLength': 1,
          },
          'evidence_message_ids': evidenceMessageIdsSchema,
          'uncertainties': <String, Object?>{
            'type': 'array',
            'items': uncertaintySchema,
          },
          'confidence': <String, Object?>{
            'enum': <Object?>['low', 'medium', 'high'],
          },
        },
      },
    },
  },
};

const threadAnalysisResultSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>[
    'schema_version',
    'thread_id',
    'current_state',
    'decisions',
    'open_questions',
    'commitments',
    'deadlines',
    'risks_or_contradictions',
    'recommended_next_action',
    'uncertainties',
  ],
  'properties': <String, Object?>{
    'schema_version': <String, Object?>{'const': '1.0'},
    'thread_id': <String, Object?>{'type': 'string', 'minLength': 1},
    'current_state': <String, Object?>{'type': 'string', 'minLength': 1},
    'decisions': evidencedTextArraySchema,
    'open_questions': evidencedTextArraySchema,
    'commitments': evidencedTextArraySchema,
    'deadlines': <String, Object?>{
      'type': 'array',
      'items': evidencedDeadlineSchema,
    },
    'risks_or_contradictions': evidencedTextArraySchema,
    'recommended_next_action': evidencedTextSchema,
    'uncertainties': <String, Object?>{
      'type': 'array',
      'items': uncertaintySchema,
    },
  },
};

const draftResultSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>[
    'schema_version',
    'thread_id',
    'from_identity',
    'to',
    'cc',
    'subject',
    'body_text',
    'questions_addressed',
    'commitments',
    'facts_requiring_confirmation',
    'evidence_message_ids',
  ],
  'properties': <String, Object?>{
    'schema_version': <String, Object?>{'const': '1.0'},
    'thread_id': <String, Object?>{'type': 'string', 'minLength': 1},
    'from_identity': <String, Object?>{'type': 'string', 'minLength': 3},
    'to': <String, Object?>{
      'type': 'array',
      'minItems': 1,
      'items': <String, Object?>{'type': 'string', 'minLength': 3},
    },
    'cc': <String, Object?>{
      'type': 'array',
      'items': <String, Object?>{'type': 'string', 'minLength': 3},
    },
    'subject': <String, Object?>{'type': 'string', 'minLength': 1},
    'body_text': <String, Object?>{'type': 'string', 'minLength': 1},
    'questions_addressed': evidencedTextArraySchema,
    'commitments': evidencedTextArraySchema,
    'facts_requiring_confirmation': evidencedTextArraySchema,
    'evidence_message_ids': evidenceMessageIdsSchema,
  },
};

const temporalClaimSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>['text', 'kind'],
  'properties': <String, Object?>{
    'text': <String, Object?>{'type': 'string', 'minLength': 1},
    'kind': <String, Object?>{
      'enum': <Object?>['explicit', 'inferred', 'none'],
    },
    'date_time': <String, Object?>{'type': 'string', 'format': 'date-time'},
  },
};

const uncertaintySchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>['text'],
  'properties': <String, Object?>{
    'text': <String, Object?>{'type': 'string', 'minLength': 1},
    'evidence_message_ids': <String, Object?>{
      'type': 'array',
      'items': <String, Object?>{'type': 'string', 'minLength': 1},
    },
  },
};

const evidencedTextSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>['text', 'evidence_message_ids'],
  'properties': <String, Object?>{
    'text': <String, Object?>{'type': 'string', 'minLength': 1},
    'evidence_message_ids': evidenceMessageIdsSchema,
  },
};

const evidencedTextArraySchema = <String, Object?>{
  'type': 'array',
  'items': evidencedTextSchema,
};

const evidencedDeadlineSchema = <String, Object?>{
  'type': 'object',
  'additionalProperties': false,
  'required': <Object?>['text', 'kind', 'evidence_message_ids'],
  'properties': <String, Object?>{
    'text': <String, Object?>{'type': 'string', 'minLength': 1},
    'kind': <String, Object?>{
      'enum': <Object?>['explicit', 'inferred'],
    },
    'evidence_message_ids': evidenceMessageIdsSchema,
  },
};

const evidenceMessageIdsSchema = <String, Object?>{
  'type': 'array',
  'minItems': 1,
  'items': <String, Object?>{'type': 'string', 'minLength': 1},
};
