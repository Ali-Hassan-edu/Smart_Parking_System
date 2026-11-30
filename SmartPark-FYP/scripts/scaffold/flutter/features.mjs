const enumImport = (type) =>
  `package:smartpark/core/enums/${type.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase()}.dart`;

function snake(name) {
  return name.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase();
}

function paramNames(signature) {
  return [...signature.matchAll(/\b([a-z][A-Za-z0-9]*)\b/g)]
    .map((match) => match[1])
    .filter((name) => name !== 'required');
}

function dartType(field) {
  const [, kind, type] = field;
  switch (kind) {
    case 'string':
      return 'String';
    case 'string?':
      return 'String?';
    case 'int':
      return 'int';
    case 'bool':
      return 'bool';
    case 'datetime':
      return 'DateTime';
    case 'datetime?':
      return 'DateTime?';
    case 'enum':
      return type;
    case 'money':
      return 'Money';
    case 'strings':
      return 'List<String>';
    default:
      throw new Error(`Unknown field kind ${kind}`);
  }
}

function isOptional(field) {
  return field[1] === 'string?' || field[1] === 'datetime?';
}

function entitySource(entity) {
  const imports = new Set();
  for (const field of entity.fields) {
    if (field[1] === 'enum') {
      imports.add(enumImport(field[2]));
    }
    if (field[1] === 'money') {
      imports.add('package:smartpark/core/utils/money.dart');
    }
  }
  const importBlock = [...imports].sort().map((item) => `import '${item}';`).join('\n');
  const params = entity.fields
    .map((field) => `    ${isOptional(field) ? '' : 'required '}this.${field[0]},`)
    .join('\n');
  const fields = entity.fields
    .map((field) => `  final ${dartType(field)} ${field[0]};`)
    .join('\n');
  const note = entity.name === 'ParkingSlot'
      ? '/// Reservation, occupancy, and sensor health are stored separately.\n'
      : '';
  return `${importBlock ? importBlock + '\n\n' : ''}${note}class ${entity.name} {
  const ${entity.name}({
${params}
  });

${fields}
}
`;
}

function modelSource(entity) {
  const imports = new Set([
    'package:smartpark/core/utils/json.dart',
    `package:smartpark/features/${entity.feature}/domain/entities/${entity.file}.dart`,
  ]);
  for (const field of entity.fields) {
    if (field[1] === 'enum') {
      imports.add(enumImport(field[2]));
    }
    if (field[1] === 'money') {
      imports.add('package:smartpark/core/utils/money.dart');
    }
  }
  const importBlock = [...imports].sort().map((item) => `import '${item}';`).join('\n');
  const params = entity.fields
    .map((field) => `    ${isOptional(field) ? '' : 'required '}this.${field[0]},`)
    .join('\n');
  const fields = entity.fields
    .map((field) => `  final ${dartType(field)} ${field[0]};`)
    .join('\n');
  const fromJson = entity.fields.map((field) => {
    const [name, kind, type] = field;
    switch (kind) {
      case 'string':
        return `      ${name}: Json.string(json, '${name}'),`;
      case 'string?':
        return `      ${name}: Json.optionalString(json, '${name}'),`;
      case 'int':
        return `      ${name}: Json.integer(json, '${name}'),`;
      case 'bool':
        return `      ${name}: Json.boolean(json, '${name}'),`;
      case 'datetime':
        return `      ${name}: Json.utc(json, '${name}'),`;
      case 'datetime?':
        return `      ${name}: Json.optionalUtc(json, '${name}'),`;
      case 'enum':
        return `      ${name}: Json.enumeration(${type}.values, json, '${name}'),`;
      case 'money':
        return `      ${name}: Json.money(json, '${name}'),`;
      case 'strings':
        return `      ${name}: Json.stringList(json, '${name}'),`;
      default:
        throw new Error(kind);
    }
  }).join('\n');
  const toJson = entity.fields.map((field) => {
    const [name, kind] = field;
    switch (kind) {
      case 'datetime':
        return `        '${name}': ${name}.toUtc().toIso8601String(),`;
      case 'datetime?':
        return `        '${name}': ${name}?.toUtc().toIso8601String(),`;
      case 'enum':
        return `        '${name}': ${name}.name,`;
      case 'money':
        return `        '${name}': ${name}.toJson(),`;
      default:
        return `        '${name}': ${name},`;
    }
  }).join('\n');
  const toEntity = entity.fields.map((field) => `        ${field[0]}: ${field[0]},`).join('\n');
  return `${importBlock}

class ${entity.name}Model {
  const ${entity.name}Model({
${params}
  });

${fields}

  factory ${entity.name}Model.fromJson(Map<String, dynamic> json) {
    return ${entity.name}Model(
${fromJson}
    );
  }

  Map<String, dynamic> toJson() => {
${toJson}
      };

  ${entity.name} toEntity() {
    return ${entity.name}(
${toEntity}
    );
  }
}
`;
}

function mentions(text, name) {
  return new RegExp('\\b' + name + '\\b').test(text);
}

function usedEntities(feature, text) {
  return feature.entities.filter((entity) => mentions(text, entity.name));
}

function repositorySource(feature) {
  const main = feature.entities[0];
  const text = feature.methods.map((method) => `${method[1]} ${method[2]}`).join(' ');
  const imports = usedEntities(feature, text)
    .map((entity) => `import 'package:smartpark/features/${feature.name}/domain/entities/${entity.file}.dart';`)
    .join('\n');
  const methods = feature.methods.map((method) => {
    const [name, returns, params] = method;
    const signature = params ? `${returns} ${name}(${params});` : `${returns} ${name}();`;
    return `  ${signature}`;
  }).join('\n');
  return `${imports}

abstract interface class ${main.name}Repository {
${methods}
}
`;
}

function camel(name) {
  return name.charAt(0).toLowerCase() + name.slice(1);
}

function unimplemented(owner, methodName) {
  return `    throw UnimplementedError(
      '${owner}.${methodName} is not implemented in Phase 1.',
    );`;
}

function repositoryImplSource(feature) {
  const main = feature.entities[0];
  const text = feature.methods.map((method) => `${method[1]} ${method[2]}`).join(' ');
  const imports = [
    `import 'package:smartpark/features/${feature.name}/data/datasources/${snake(main.name)}_local_datasource.dart';`,
    `import 'package:smartpark/features/${feature.name}/data/datasources/${snake(main.name)}_remote_datasource.dart';`,
    `import 'package:smartpark/features/${feature.name}/domain/repositories/${snake(main.name)}_repository.dart';`,
    ...usedEntities(feature, text).map(
      (entity) => `import 'package:smartpark/features/${feature.name}/domain/entities/${entity.file}.dart';`,
    ),
  ].sort().join('\n');
  const methods = feature.methods.map((method) => {
    const [name, returns, params] = method;
    const args = params ? `(${params})` : '()';
    return `  @override
  ${returns} ${name}${args} {
${unimplemented(`${main.name}Repository`, name)}
  }`;
  }).join('\n\n');
  return `${imports}

class ${main.name}RepositoryImpl implements ${main.name}Repository {
  const ${main.name}RepositoryImpl({required this.remote, required this.local});

  final ${main.name}RemoteDataSource remote;
  final ${main.name}LocalDataSource local;

${methods}
}
`;
}

function remoteSource(feature) {
  const main = feature.entities[0];
  return `import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/${feature.name}/data/models/${main.file}_model.dart';

class ${main.name}RemoteDataSource {
  const ${main.name}RemoteDataSource(this.client);

  final ApiClient client;

  Future<List<${main.name}Model>> fetchAll() {
    throw UnimplementedError(
      '${main.name}RemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
`;
}

function localSource(feature) {
  const main = feature.entities[0];
  return `import 'package:smartpark/features/${feature.name}/data/models/${main.file}_model.dart';

class ${main.name}LocalDataSource {
  const ${main.name}LocalDataSource();

  Future<void> cache(List<${main.name}Model> items) {
    throw UnimplementedError(
      '${main.name}LocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}
`;
}

function usecaseSource(feature, usecase) {
  const main = feature.entities[0];
  const [className, returns, params] = usecase;
  const entityImports = usedEntities(feature, `${returns} ${params ?? ''}`)
    .map((entity) => `import 'package:smartpark/features/${feature.name}/domain/entities/${entity.file}.dart';`)
    .join('\n');
  const args = params ? `(${params})` : '()';
  return `${entityImports}
import 'package:smartpark/features/${feature.name}/domain/repositories/${snake(main.name)}_repository.dart';

class ${className} {
  const ${className}(this.repository);

  final ${main.name}Repository repository;

  ${returns} call${args} {
${unimplemented(className, 'call')}
  }
}
`;
}

function stateSource(feature) {
  const main = feature.entities[0];
  return `class ${main.name}State {
  const ${main.name}State({
    this.isLoading = false,
    this.errorMessage,
  });

  const ${main.name}State.initial() : this();

  final bool isLoading;
  final String? errorMessage;
}
`;
}

function providerSource(feature) {
  const main = feature.entities[0];
  const repoVar = `${camel(main.name)}RepositoryProvider`;
  const usecaseImports = feature.usecases
    .map((usecase) => `import 'package:smartpark/features/${feature.name}/domain/usecases/${snake(usecase[0])}.dart';`)
    .join('\n');
  const usecaseProviders = feature.usecases.map((usecase) => {
    const variable = `${camel(usecase[0])}Provider`;
    return `final ${variable} = Provider<${usecase[0]}>((ref) {
  return ${usecase[0]}(ref.watch(${repoVar}));
});`;
  }).join('\n\n');
  return `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/${feature.name}/data/datasources/${snake(main.name)}_local_datasource.dart';
import 'package:smartpark/features/${feature.name}/data/datasources/${snake(main.name)}_remote_datasource.dart';
import 'package:smartpark/features/${feature.name}/data/repositories/${snake(main.name)}_repository_impl.dart';
import 'package:smartpark/features/${feature.name}/domain/repositories/${snake(main.name)}_repository.dart';
import 'package:smartpark/features/${feature.name}/presentation/states/${snake(main.name)}_state.dart';
${usecaseImports}

${usecaseProviders}

final ${repoVar} = Provider<${main.name}Repository>((ref) {
  return ${main.name}RepositoryImpl(
    remote: ${main.name}RemoteDataSource(ref.watch(apiClientProvider)),
    local: const ${main.name}LocalDataSource(),
  );
});

class ${main.name}Controller extends Notifier<${main.name}State> {
  @override
  ${main.name}State build() => const ${main.name}State.initial();

  void markUnavailable() {
    state = const ${main.name}State(
      errorMessage: '${feature.name} is not implemented in Phase 1.',
    );
  }
}

final ${camel(main.name)}ControllerProvider =
    NotifierProvider<${main.name}Controller, ${main.name}State>(
  ${main.name}Controller.new,
);
`;
}

const stamp = [
  ['createdAt', 'datetime'],
  ['updatedAt', 'datetime'],
];

const features = [
  {
    name: 'authentication',
    entities: [
      { name: 'AuthSession', file: 'auth_session', fields: [['userId', 'string'], ['role', 'enum', 'UserRole'], ['expiresAt', 'datetime']] },
      { name: 'LoginCredentials', file: 'login_credentials', fields: [['email', 'string'], ['password', 'string']] },
    ],
    methods: [
      ['login', 'Future<AuthSession>', 'LoginCredentials credentials'],
      ['register', 'Future<AuthSession>', 'LoginCredentials credentials'],
    ],
    usecases: [
      ['Login', 'Future<AuthSession>', 'LoginCredentials credentials'],
      ['RegisterAccount', 'Future<AuthSession>', 'LoginCredentials credentials'],
    ],
  },
  {
    name: 'users',
    entities: [{
      name: 'User',
      file: 'user',
      fields: [['id', 'string'], ['email', 'string'], ['fullName', 'string'], ['role', 'enum', 'UserRole'], ['status', 'enum', 'AccountStatus'], ['phoneNumber', 'string?'], ...stamp],
    }],
    methods: [['getUser', 'Future<User>', 'String userId'], ['listUsers', 'Future<List<User>>', '']],
    usecases: [['GetUser', 'Future<User>', 'String userId'], ['ListUsers', 'Future<List<User>>', '']],
  },
  {
    name: 'roles',
    entities: [{
      name: 'UserRoleDefinition',
      file: 'user_role_definition',
      fields: [['id', 'string'], ['name', 'string'], ['description', 'string'], ['permissions', 'strings'], ...stamp],
    }],
    methods: [['listRoles', 'Future<List<UserRoleDefinition>>', '']],
    usecases: [['ListRoles', 'Future<List<UserRoleDefinition>>', '']],
  },
  {
    name: 'profile',
    entities: [{
      name: 'UserProfile',
      file: 'user_profile',
      fields: [['id', 'string'], ['userId', 'string'], ['fullName', 'string'], ['email', 'string'], ['phoneNumber', 'string?'], ...stamp],
    }],
    methods: [['getProfile', 'Future<UserProfile>', 'String userId']],
    usecases: [['GetProfile', 'Future<UserProfile>', 'String userId'], ['UpdateProfile', 'Future<UserProfile>', 'UserProfile profile']],
  },
  {
    name: 'vehicles',
    entities: [{
      name: 'Vehicle',
      file: 'vehicle',
      fields: [['id', 'string'], ['userId', 'string'], ['plateNumber', 'string'], ['type', 'enum', 'VehicleType'], ['nickname', 'string?'], ...stamp],
    }],
    methods: [['listVehicles', 'Future<List<Vehicle>>', 'String userId'], ['saveVehicle', 'Future<Vehicle>', 'Vehicle vehicle']],
    usecases: [['ListVehicles', 'Future<List<Vehicle>>', 'String userId'], ['SaveVehicle', 'Future<Vehicle>', 'Vehicle vehicle']],
  },
  {
    name: 'facilities',
    entities: [{
      name: 'ParkingFacility',
      file: 'parking_facility',
      fields: [['id', 'string'], ['name', 'string'], ['address', 'string'], ['totalSlots', 'int'], ['isActive', 'bool'], ...stamp],
    }],
    methods: [['listFacilities', 'Future<List<ParkingFacility>>', ''], ['getFacility', 'Future<ParkingFacility>', 'String facilityId']],
    usecases: [['ListFacilities', 'Future<List<ParkingFacility>>', ''], ['GetFacility', 'Future<ParkingFacility>', 'String facilityId']],
  },
  {
    name: 'floors',
    entities: [{
      name: 'ParkingFloor',
      file: 'parking_floor',
      fields: [['id', 'string'], ['facilityId', 'string'], ['name', 'string'], ['level', 'int'], ...stamp],
    }],
    methods: [['listFloors', 'Future<List<ParkingFloor>>', 'String facilityId']],
    usecases: [['ListFloors', 'Future<List<ParkingFloor>>', 'String facilityId']],
  },
  {
    name: 'zones',
    entities: [{
      name: 'ParkingZone',
      file: 'parking_zone',
      fields: [['id', 'string'], ['facilityId', 'string'], ['floorId', 'string'], ['name', 'string'], ...stamp],
    }],
    methods: [['listZones', 'Future<List<ParkingZone>>', 'String floorId']],
    usecases: [['ListZones', 'Future<List<ParkingZone>>', 'String floorId']],
  },
  {
    name: 'parking',
    entities: [{
      name: 'ParkingSlot',
      file: 'parking_slot',
      fields: [
        ['id', 'string'], ['facilityId', 'string'], ['floorId', 'string'], ['zoneId', 'string'],
        ['code', 'string'], ['type', 'enum', 'SlotType'], ['reservationStatus', 'enum', 'SlotStatus'],
        ['occupancy', 'enum', 'OccupancyStatus'], ['sensorHealth', 'enum', 'SensorHealthStatus'], ...stamp,
      ],
    }],
    methods: [['listSlots', 'Future<List<ParkingSlot>>', 'String facilityId'], ['getSlot', 'Future<ParkingSlot>', 'String slotId']],
    usecases: [['ListSlots', 'Future<List<ParkingSlot>>', 'String facilityId'], ['GetSlot', 'Future<ParkingSlot>', 'String slotId']],
  },
  {
    name: 'layout_editor',
    entities: [{
      name: 'LayoutDocument',
      file: 'layout_document',
      fields: [['id', 'string'], ['facilityId', 'string'], ['name', 'string'], ['updatedAt', 'datetime']],
    }],
    methods: [['getLayoutDocument', 'Future<LayoutDocument>', 'String facilityId']],
    usecases: [['GetLayoutDocument', 'Future<LayoutDocument>', 'String facilityId']],
  },
  {
    name: 'bookings',
    entities: [
      {
        name: 'Booking',
        file: 'booking',
        fields: [
          ['id', 'string'], ['userId', 'string'], ['vehicleId', 'string'], ['facilityId', 'string'],
          ['slotId', 'string'], ['status', 'enum', 'BookingStatus'],
          ['scheduledStart', 'datetime'], ['scheduledEnd', 'datetime'], ...stamp,
        ],
      },
      {
        name: 'BookingRequest',
        file: 'booking_request',
        fields: [['facilityId', 'string'], ['slotId', 'string'], ['vehicleId', 'string'], ['scheduledStart', 'datetime'], ['scheduledEnd', 'datetime']],
      },
      {
        name: 'BookingEstimate',
        file: 'booking_estimate',
        fields: [['amount', 'money'], ['durationMinutes', 'int'], ['arrivesBy', 'datetime']],
      },
    ],
    methods: [
      ['createBooking', 'Future<Booking>', 'BookingRequest request'],
      ['getBookings', 'Future<List<Booking>>', ''],
      ['getBookingDetails', 'Future<Booking>', 'String bookingId'],
      ['checkAvailability', 'Future<bool>', '{required String slotId, required DateTime start, required DateTime end}'],
      ['cancelBooking', 'Future<void>', 'String bookingId'],
      ['extendBooking', 'Future<Booking>', '{required String bookingId, required DateTime newEnd}'],
    ],
    usecases: [
      ['CreateBooking', 'Future<Booking>', 'BookingRequest request'],
      ['GetBookings', 'Future<List<Booking>>', ''],
      ['GetBookingDetails', 'Future<Booking>', 'String bookingId'],
      ['CheckBookingAvailability', 'Future<bool>', '{required String slotId, required DateTime start, required DateTime end}'],
      ['CancelBooking', 'Future<void>', 'String bookingId'],
      ['ExtendBooking', 'Future<Booking>', '{required String bookingId, required DateTime newEnd}'],
    ],
  },
  {
    name: 'tickets',
    entities: [{
      name: 'ParkingTicket',
      file: 'parking_ticket',
      fields: [['id', 'string'], ['bookingId', 'string'], ['code', 'string'], ['issuedAt', 'datetime'], ['expiresAt', 'datetime'], ['usedAt', 'datetime?']],
    }],
    methods: [['getTicket', 'Future<ParkingTicket>', 'String bookingId']],
    usecases: [['GetTicket', 'Future<ParkingTicket>', 'String bookingId']],
  },
  {
    name: 'guidance',
    entities: [{
      name: 'GuidanceInstruction',
      file: 'guidance_instruction',
      fields: [['bookingId', 'string'], ['slotCode', 'string'], ['message', 'string']],
    }],
    methods: [['getGuidance', 'Future<GuidanceInstruction>', 'String bookingId']],
    usecases: [['GetGuidance', 'Future<GuidanceInstruction>', 'String bookingId']],
  },
  {
    name: 'sessions',
    entities: [{
      name: 'ParkingSession',
      file: 'parking_session',
      fields: [
        ['id', 'string'], ['bookingId', 'string?'], ['vehicleId', 'string'], ['slotId', 'string'],
        ['facilityId', 'string'], ['status', 'enum', 'SessionStatus'],
        ['entryAt', 'datetime?'], ['exitAt', 'datetime?'], ...stamp,
      ],
    }],
    methods: [['getSession', 'Future<ParkingSession>', 'String sessionId'], ['listActiveSessions', 'Future<List<ParkingSession>>', 'String facilityId']],
    usecases: [['GetSession', 'Future<ParkingSession>', 'String sessionId'], ['ListActiveSessions', 'Future<List<ParkingSession>>', 'String facilityId']],
  },
  {
    name: 'gate_control',
    entities: [
      {
        name: 'Gate',
        file: 'gate',
        fields: [['id', 'string'], ['facilityId', 'string'], ['name', 'string'], ['direction', 'string'], ['status', 'enum', 'GateStatus'], ...stamp],
      },
      {
        name: 'GateEvent',
        file: 'gate_event',
        fields: [['id', 'string'], ['gateId', 'string'], ['sessionId', 'string?'], ['eventType', 'string'], ['authorized', 'bool'], ['occurredAt', 'datetime']],
      },
    ],
    methods: [['listGates', 'Future<List<Gate>>', 'String facilityId'], ['listGateEvents', 'Future<List<GateEvent>>', 'String gateId']],
    usecases: [['ListGates', 'Future<List<Gate>>', 'String facilityId']],
  },
  {
    name: 'billing',
    entities: [
      {
        name: 'PricingRule',
        file: 'pricing_rule',
        fields: [['id', 'string'], ['facilityId', 'string'], ['name', 'string'], ['hourlyRate', 'money'], ['peakMultiplierBasisPoints', 'int'], ...stamp],
      },
      {
        name: 'FeeBreakdown',
        file: 'fee_breakdown',
        fields: [['sessionId', 'string'], ['hourlyRate', 'money'], ['peakMultiplierBasisPoints', 'int'], ['durationMinutes', 'int'], ['total', 'money']],
      },
    ],
    methods: [['listPricingRules', 'Future<List<PricingRule>>', 'String facilityId'], ['quoteFee', 'Future<FeeBreakdown>', 'String sessionId']],
    usecases: [['ListPricingRules', 'Future<List<PricingRule>>', 'String facilityId'], ['QuoteFee', 'Future<FeeBreakdown>', 'String sessionId']],
  },
  {
    name: 'payments',
    entities: [{
      name: 'Payment',
      file: 'payment',
      fields: [['id', 'string'], ['sessionId', 'string'], ['userId', 'string'], ['amount', 'money'], ['status', 'enum', 'PaymentStatus'], ['type', 'enum', 'TransactionType'], ...stamp],
    }],
    methods: [['getPayment', 'Future<Payment>', 'String paymentId']],
    usecases: [['GetPayment', 'Future<Payment>', 'String paymentId']],
  },
  {
    name: 'wallet',
    entities: [
      {
        name: 'Wallet',
        file: 'wallet',
        fields: [['id', 'string'], ['userId', 'string'], ['balance', 'money'], ['updatedAt', 'datetime']],
      },
      {
        name: 'WalletTransaction',
        file: 'wallet_transaction',
        fields: [['id', 'string'], ['walletId', 'string'], ['amount', 'money'], ['type', 'enum', 'TransactionType'], ['status', 'enum', 'PaymentStatus'], ['createdAt', 'datetime']],
      },
    ],
    methods: [['getWallet', 'Future<Wallet>', 'String userId'], ['listTransactions', 'Future<List<WalletTransaction>>', 'String walletId']],
    usecases: [['GetWallet', 'Future<Wallet>', 'String userId'], ['AddDemoFunds', 'Future<Wallet>', '{required String userId, required int minorUnits}']],
  },
  {
    name: 'receipts',
    entities: [{
      name: 'Receipt',
      file: 'receipt',
      fields: [['id', 'string'], ['paymentId', 'string'], ['sessionId', 'string'], ['userId', 'string'], ['total', 'money'], ['issuedAt', 'datetime']],
    }],
    methods: [['getReceipt', 'Future<Receipt>', 'String receiptId']],
    usecases: [['GetReceipt', 'Future<Receipt>', 'String receiptId']],
  },
  {
    name: 'history',
    entities: [{
      name: 'ParkingHistory',
      file: 'parking_history',
      fields: [['id', 'string'], ['userId', 'string'], ['sessionId', 'string'], ['facilityName', 'string'], ['slotCode', 'string'], ['startedAt', 'datetime'], ['endedAt', 'datetime'], ['total', 'money']],
    }],
    methods: [['listHistory', 'Future<List<ParkingHistory>>', 'String userId']],
    usecases: [['ListHistory', 'Future<List<ParkingHistory>>', 'String userId']],
  },
  {
    name: 'notifications',
    entities: [{
      name: 'Notification',
      file: 'notification',
      fields: [['id', 'string'], ['userId', 'string'], ['title', 'string'], ['body', 'string'], ['type', 'enum', 'NotificationType'], ['isRead', 'bool'], ['createdAt', 'datetime']],
    }],
    methods: [['listNotifications', 'Future<List<Notification>>', 'String userId']],
    usecases: [['ListNotifications', 'Future<List<Notification>>', 'String userId']],
  },
  {
    name: 'analytics',
    entities: [
      {
        name: 'OccupancySnapshot',
        file: 'occupancy_snapshot',
        fields: [['id', 'string'], ['facilityId', 'string'], ['capturedAt', 'datetime'], ['occupiedSlots', 'int'], ['totalSlots', 'int']],
      },
      {
        name: 'AnalyticsSummary',
        file: 'analytics_summary',
        fields: [['facilityId', 'string'], ['from', 'datetime'], ['to', 'datetime'], ['averageOccupancyBasisPoints', 'int'], ['revenue', 'money']],
      },
    ],
    methods: [['listSnapshots', 'Future<List<OccupancySnapshot>>', 'String facilityId']],
    usecases: [['ListSnapshots', 'Future<List<OccupancySnapshot>>', 'String facilityId']],
  },
  {
    name: 'reports',
    entities: [{
      name: 'Report',
      file: 'report',
      fields: [['id', 'string'], ['name', 'string'], ['status', 'string'], ['generatedAt', 'datetime']],
    }],
    methods: [['listReports', 'Future<List<Report>>', '']],
    usecases: [['ListReports', 'Future<List<Report>>', '']],
  },
  {
    name: 'prediction',
    entities: [{
      name: 'ParkingPrediction',
      file: 'parking_prediction',
      fields: [['id', 'string'], ['facilityId', 'string'], ['weekday', 'int'], ['hour', 'int'], ['predictedOccupancyBasisPoints', 'int'], ['generatedAt', 'datetime']],
    }],
    methods: [['listPredictions', 'Future<List<ParkingPrediction>>', 'String facilityId']],
    usecases: [['ListPredictions', 'Future<List<ParkingPrediction>>', 'String facilityId']],
  },
  {
    name: 'device_health',
    entities: [
      { name: 'Sensor', file: 'sensor', fields: [['id', 'string'], ['facilityId', 'string'], ['slotId', 'string'], ['code', 'string'], ['health', 'enum', 'SensorHealthStatus'], ...stamp] },
      { name: 'SensorReading', file: 'sensor_reading', fields: [['id', 'string'], ['sensorId', 'string'], ['occupied', 'bool'], ['sequence', 'int'], ['recordedAt', 'datetime']] },
      { name: 'SensorHeartbeat', file: 'sensor_heartbeat', fields: [['id', 'string'], ['sensorId', 'string'], ['sequence', 'int'], ['recordedAt', 'datetime']] },
      { name: 'SensorDiagnostic', file: 'sensor_diagnostic', fields: [['id', 'string'], ['sensorId', 'string'], ['summary', 'string'], ['recordedAt', 'datetime']] },
    ],
    methods: [['listSensors', 'Future<List<Sensor>>', 'String facilityId'], ['listReadings', 'Future<List<SensorReading>>', 'String sensorId']],
    usecases: [['ListSensors', 'Future<List<Sensor>>', 'String facilityId']],
  },
  {
    name: 'alerts',
    entities: [{
      name: 'Alert',
      file: 'alert',
      fields: [['id', 'string'], ['facilityId', 'string'], ['sensorId', 'string?'], ['severity', 'enum', 'AlertSeverity'], ['title', 'string'], ['message', 'string'], ['createdAt', 'datetime'], ['acknowledgedAt', 'datetime?']],
    }],
    methods: [['listAlerts', 'Future<List<Alert>>', 'String facilityId']],
    usecases: [['ListAlerts', 'Future<List<Alert>>', 'String facilityId']],
  },
  {
    name: 'settings',
    entities: [{
      name: 'AuditLog',
      file: 'audit_log',
      fields: [['id', 'string'], ['actorId', 'string'], ['action', 'string'], ['targetType', 'string'], ['targetId', 'string'], ['occurredAt', 'datetime']],
    }],
    methods: [['listAuditLogs', 'Future<List<AuditLog>>', '']],
    usecases: [['ListAuditLogs', 'Future<List<AuditLog>>', '']],
  },
  {
    name: 'support',
    entities: [{
      name: 'SupportRequest',
      file: 'support_request',
      fields: [['id', 'string'], ['userId', 'string'], ['subject', 'string'], ['message', 'string'], ['createdAt', 'datetime']],
    }],
    methods: [['submitRequest', 'Future<SupportRequest>', 'SupportRequest request']],
    usecases: [['SubmitSupportRequest', 'Future<SupportRequest>', 'SupportRequest request']],
  },
  {
    name: 'driver_dashboard',
    entities: [{
      name: 'DriverOverview',
      file: 'driver_overview',
      fields: [['userId', 'string'], ['activeBookingId', 'string?'], ['walletBalance', 'money']],
    }],
    methods: [['loadOverview', 'Future<DriverOverview>', 'String userId']],
    usecases: [['LoadDriverOverview', 'Future<DriverOverview>', 'String userId']],
  },
  {
    name: 'admin_dashboard',
    entities: [{
      name: 'AdminOverview',
      file: 'admin_overview',
      fields: [['facilityId', 'string'], ['availableSlots', 'int'], ['occupiedSlots', 'int'], ['activeSessions', 'int']],
    }],
    methods: [['loadOverview', 'Future<AdminOverview>', 'String facilityId']],
    usecases: [['LoadAdminOverview', 'Future<AdminOverview>', 'String facilityId']],
  },
  {
    name: 'operator_dashboard',
    entities: [{
      name: 'OperatorOverview',
      file: 'operator_overview',
      fields: [['facilityId', 'string'], ['pendingArrivals', 'int'], ['activeSessions', 'int']],
    }],
    methods: [['loadOverview', 'Future<OperatorOverview>', 'String facilityId']],
    usecases: [['LoadOperatorOverview', 'Future<OperatorOverview>', 'String facilityId']],
  },
];

export function featureFiles() {
  const files = {};
  for (const feature of features) {
    feature.entities.forEach((entity) => {
      entity.feature = feature.name;
    });
    const main = feature.entities[0];
    for (const entity of feature.entities) {
      files[`features/${feature.name}/domain/entities/${entity.file}.dart`] = entitySource(entity);
      files[`features/${feature.name}/data/models/${entity.file}_model.dart`] = modelSource(entity);
    }
    files[`features/${feature.name}/domain/repositories/${snake(main.name)}_repository.dart`] = repositorySource(feature);
    files[`features/${feature.name}/data/repositories/${snake(main.name)}_repository_impl.dart`] = repositoryImplSource(feature);
    files[`features/${feature.name}/data/datasources/${snake(main.name)}_remote_datasource.dart`] = remoteSource(feature);
    files[`features/${feature.name}/data/datasources/${snake(main.name)}_local_datasource.dart`] = localSource(feature);
    for (const usecase of feature.usecases) {
      files[`features/${feature.name}/domain/usecases/${snake(usecase[0])}.dart`] = usecaseSource(feature, usecase);
    }
    files[`features/${feature.name}/presentation/states/${snake(main.name)}_state.dart`] = stateSource(feature);
    files[`features/${feature.name}/presentation/providers/${snake(main.name)}_provider.dart`] = providerSource(feature);
    files[`features/${feature.name}/presentation/widgets/.gitkeep`] = '';
  }
  return files;
}
