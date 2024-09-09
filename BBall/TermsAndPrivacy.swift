//
//  TermsAndPrivacy.swift
//  BBall
//
//  Created by harry bloch on 9/9/24.
//

import SwiftUI

struct TermsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group {
                    VStack(alignment: .leading) {
                        Text("Area Calculator Floor Planner Terms of Service")
                            .font(.title2)
                            .bold()
                        Text("1. Terms")
                            .font(.title3)
                            .bold()
                        Text("By accessing our app, Area Calculator Floor Planner, you are agreeing to be bound by these terms of service, all applicable laws and regulations, and agree that you are responsible for compliance with any applicable local laws. If you do not agree with any of these terms, you are prohibited from using or accessing Area Calculator Floor Planner. The materials contained in Area Calculator Floor Planner are protected by applicable copyright and trademark law.")
                        
                        Text("2. Use License").font(.title3).bold()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("a. Permission is granted to temporarily download one copy of Area Calculator Floor Planner per device for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:")
                            Text("i. modify or copy the materials;")
                            Text("ii. use the materials for any commercial purpose, or for any public display (commercial or non-commercial);")
                            Text("iii. attempt to decompile or reverse engineer any software contained in Area Calculator Floor Planner;")
                            Text("iv. remove any copyright or other proprietary notations from the materials; or")
                            Text("v. transfer the materials to another person or 'mirror' the materials on any other server.")
                            Text("b. This license shall automatically terminate if you violate any of these restrictions and may be terminated by Area Calculator Floor Planner at any time. Upon terminating your viewing of these materials or upon the termination of this license, you must destroy any downloaded materials in your possession whether in electronic or printed format.")
                        }

                        Text("3. Disclaimer").font(.title3).bold()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("a. The materials within Area Calculator Floor Planner are provided on an 'as is' basis. Area Calculator Floor Planner makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.")
                            Text("b. Further, Area Calculator Floor Planner does not warrant or make any representations concerning the accuracy, likely results, or reliability of the use of the materials on its website or otherwise relating to such materials or on any sites linked to Area Calculator Floor Planner.")
                        }
                    }
                }
                
                Group {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("4. Limitations").font(.title3).bold()
                        Text("In no event shall Area Calculator Floor Planner or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use Area Calculator Floor Planner, even if Area Calculator Floor Planner or a Area Calculator Floor Planner authorized representative has been notified orally or in writing of the possibility of such damage.")
                        Text("5. Accuracy of materials").font(.title3).bold()
                        Text("The materials appearing in Area Calculator Floor Planner could include technical, typographical, or photographic errors. Area Calculator Floor Planner does not warrant that any of the materials on Area Calculator Floor Planner are accurate, complete or current. Area Calculator Floor Planner may make changes to the materials contained in Area Calculator Floor Planner at any time without notice. However, Area Calculator Floor Planner does not make any commitment to update the materials.")
                        Text("6. Links").font(.title3).bold()
                        Text("Area Calculator Floor Planner has not reviewed all of the sites linked to its app and is not responsible for the contents of any such linked site. The inclusion of any link does not imply endorsement by Area Calculator Floor Planner of the site. Use of any such linked website is at the user's own risk.")
                        Text("7. Modifications").font(.title3).bold()
                        Text("Area Calculator Floor Planner may revise these terms of service for its app at any time without notice. By using Area Calculator Floor Planner you are agreeing to be bound by the then current version of these terms of service.")
                        Text("8. Governing Law").font(.title3).bold()
                        Text("These terms and conditions are governed by and construed in accordance with the laws of NY and you irrevocably submit to the exclusive jurisdiction of the courts in that State or location.")
                    }
                }.padding()
            }
        }
        .navigationBarTitle("Terms of Service", displayMode: .inline)
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group {
                    VStack(alignment: .leading) {
                        Text("Privacy Policy").font(.title2).bold()
                        Text("Your privacy is important to us. It is Area Calculator Floor Planner's policy to respect your privacy regarding any information we may collect from you through our app, Area Calculator Floor Planner.")
                        Text("We only ask for personal information when we truly need it to provide a service to you. We collect it by fair and lawful means, with your knowledge and consent. We also let you know why we’re collecting it and how it will be used.")
                        Text("We only retain collected information for as long as necessary to provide you with your requested service. What data we store, we’ll protect within commercially acceptable means to prevent loss and theft, as well as unauthorized access, disclosure, copying, use or modification.")
                        Text("We don’t share any personally identifying information publicly or with third-parties, except when required to by law.")
                        Text("Our app may link to external sites that are not operated by us. Please be aware that we have no control over the content and practices of these sites, and cannot accept responsibility or liability for their respective privacy policies.")
                        Text("You are free to refuse our request for your personal information, with the understanding that we may be unable to provide you with some of your desired services.")
                        Text("Your continued use of our app will be regarded as acceptance of our practices around privacy and personal information. If you have any questions about how we handle user data and personal information, feel free to contact us.")
                        Text("This policy is effective as of 1 April 2024.")
                    }
                    VStack(alignment: .leading) {
                            Text("Handling of Room Scan Data").font(.title3).bold()
                            Text("Our app, Area Calculator Floor Planner, uses RoomPlan technology to generate detailed room scans. We want to clarify the following aspects regarding room scan data:")
                            Text("Collection and Use of Room Scan Data: Our app processes room scan data locally on your device to generate floor plans and calculate room dimensions. The room scan data is used solely for the purposes of providing detailed room analytics and is stored on your device or in your individual iCloud via key storage.")
                            Text("Disclosure and Sharing of Room Scan Data: We do not share, sell, or disclose your room scan data to third parties. The processing and storage of room scan data are confined to your device and your personal iCloud account.")
                            Text("Retention of Room Scan Data: Room scan data is stored as long as you choose to keep it within the app or iCloud. You can manage or delete this data at any time through the app settings or directly from your device's storage options.")
                            Text("Security of Room Scan Data: We ensure that the storage and processing of room scan data on your device and iCloud are secured against unauthorized access. No room scan data is processed on servers, maintaining your privacy and security.")
                            Text("Your Rights and Choices Regarding Room Scan Data: You have the right to manage, export, or delete your room scan data at any time. Refusing to provide room scan data may limit the functionality of our app as it pertains to creating and storing digital floor plans and estimating square footage.")
                        }
                }.padding()
            }
        }
        .navigationBarTitle("Privacy Policy", displayMode: .inline)
    }
}


