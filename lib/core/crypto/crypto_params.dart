                                                                         
class CryptoParams {
  CryptoParams._();

                                     
  static const List<int> magic = [0x46, 0x4F, 0x47, 0x47, 0x59, 0x58];
                                                          

                                       
  static const int currentVersion = 1;

                 
  static const int keyBytes = 32;
  static const int tagBytes = 16;

                                   
  static const int saltBytes = 16;

                                                                               
  static const int baseNonceBytes = 4;
  static const int chunkNonceBytes = 12;                

                                                                          
  static const int kdfIdPbkdf2Sha256 = 1;
  static const int pbkdf2Iterations = 600000;                                   

                                                                          
                                                                         
                                          
  static const int minPbkdf2Iterations = 100000;
  static const int maxPbkdf2Iterations = 2000000;

                                                                          
                                                                            
  static const int maxHeaderBytes = 140 * 1024;

                                                       
  static const int minPasswordLength = 12;

                                                                        
  static const int chunkSize = 4 * 1024 * 1024;

                               
  static const int algoIdAes256Gcm = 1;

                   
  static const int contentTypeImage = 1;
  static const int contentTypeVideo = 2;
  static const int contentTypeFile = 3;
}