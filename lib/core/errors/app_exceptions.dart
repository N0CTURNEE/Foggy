                                                        
sealed class SaltyxException implements Exception {
  final String message;
  SaltyxException(this.message);
  @override
  String toString() => message;
}

class WrongPasswordException extends SaltyxException {
  WrongPasswordException()
      : super('Wrong password, or the file is corrupted or tampered with.');
}

class TamperedFileException extends SaltyxException {
  TamperedFileException()
      : super('Authentication failed: the file was modified or corrupted.');
}

class InvalidContainerException extends SaltyxException {
  InvalidContainerException([super.message = 'This is not a valid .foggy file.']);
}

class UnsupportedVersionException extends SaltyxException {
  UnsupportedVersionException(int v)
      : super('Unsupported .foggy version: $v. Please update the app.');
}

class FileNotFoundException extends SaltyxException {
  FileNotFoundException([super.message = 'File not found.']);
}

class PermissionDeniedException extends SaltyxException {
  PermissionDeniedException([super.message = 'Storage permission was denied.']);
}

class StorageFullException extends SaltyxException {
  StorageFullException([super.message = 'Not enough storage space to complete the operation.']);
}

class OperationCancelledException extends SaltyxException {
  OperationCancelledException([super.message = 'Operation cancelled.']);
}

class BusyException extends SaltyxException {
  BusyException([super.message = 'Another operation is still running. Please wait until it finishes.']);
}

class UnexpectedException extends SaltyxException {
                                                                           
                          
  UnexpectedException([String detail = 'the operation failed'])
      : super('Unexpected error: $detail');
}
