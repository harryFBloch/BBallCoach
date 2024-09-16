//
//  TermsAndPrivacy.swift
//  BBall
//
//  Created by harry bloch on 9/9/24.
//
//


import SwiftUI

struct TermsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Group{
                    VStack{
                        Text("Basketball Coach Team Manager Terms of Service")
                            .font(.title2)
                            .bold()
                        Text("1. Terms")
                            .font(.title3)
                            .bold()
                        Text("By accessing our app, Basketball Coach Team Manager, you are agreeing to be bound by these terms of service, all applicable laws and regulations, and agree that you are responsible for compliance with any applicable local laws. If you do not agree with any of these terms, you are prohibited from using or accessing Basketball Coach Team Manager. The materials contained in Basketball Coach Team Manager are protected by applicable copyright and trademark law.")
                        Text("2. Use License").font(.title3).bold()
                        Text("a. Permission is granted to temporarily download one copy of Basketball Coach Team Manager per device for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:")
                        Text("i. modify or copy the materials;")
                        Text("ii. use the materials for any commercial purpose, or for any public display (commercial or non-commercial);")
                        Text("iii. attempt to decompile or reverse engineer any software contained in Basketball Coach Team Manager;")
                        Text("iv. remove any copyright or other proprietary notations from the materials; or")
                        Text("v. transfer the materials to another person or 'mirror' the materials on any other server.")
                        
                    }
                }
                Group {
                    VStack{
                        Text("b. This license shall automatically terminate if you violate any of these restrictions and may be terminated by Basketball Coach Team Manager at any time. Upon terminating your viewing of these materials or upon the termination of this license, you must destroy any downloaded materials in your possession whether in electronic or printed format.")
                        Text("3. Disclaimer").font(.title3).bold()
                        Text("a. The materials within Basketball Coach Team Manager are provided on an 'as is' basis. Basketball Coach Team Manager makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.")
                        Text("b. Further, Basketball Coach Team Manager does not warrant or make any representations concerning the accuracy, likely results, or reliability of the use of the materials on its website or otherwise relating to such materials or on any sites linked to Basketball Coach Team Manager.")
                        Text("4. Limitations").font(.title3).bold()
                        Text("In no event shall Basketball Coach Team Manager or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use Basketball Coach Team Manager, even if Basketball Coach Team Manager or a Basketball Coach Team Manager authorized representative has been notified orally or in writing of the possibility of such damage. Because some jurisdictions do not allow limitations on implied warranties, or limitations of liability for consequential or incidental damages, these limitations may not apply to you.")
                        Text("5. Accuracy of materials").font(.title3).bold()
                        Text("The materials appearing in Basketball Coach Team Manager could include technical, typographical, or photographic errors. Basketball Coach Team Manager does not warrant that any of the materials on Basketball Coach Team Manager are accurate, complete or current. Basketball Coach Team Manager may make changes to the materials contained in Basketball Coach Team Manager at any time without notice. However Basketball Coach Team Manager does not make any commitment to update the materials.")
                        Text("6. Links").font(.title3).bold()
                        VStack{
                            Text("Basketball Coach Team Manager has not reviewed all of the sites linked to its app and is not responsible for the contents of any such linked site. The inclusion of any link does not imply endorsement by Basketball Coach Team Manager of the site. Use of any such linked website is at the user's own risk.")
                            Text("7. Modifications").font(.title3).bold()
                            Text("Basketball Coach Team Manager may revise these terms of service for its app at any time without notice. By using Basketball Coach Team Manager you are agreeing to be bound by the then current version of these terms of service.")
                            Text("8. Governing Law").font(.title3).bold()
                            Text("These terms and conditions are governed by and construed in accordance with the laws of NY and you irrevocably submit to the exclusive jurisdiction of the courts in that State or location.")
                        }
                    }
                }
                        }.padding()
        }
        .navigationBarTitle("Terms of Use", displayMode: .inline)
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                          Group {
                              VStack(alignment: .leading) {
                                  Text("Privacy Policy").font(.title2).bold()
                                  Text("Your privacy is important to us. It is Basketball Coach Team Manager's policy to respect your privacy regarding any information we may collect from you through our app, Basketball Coach Team Manager.")
                                  Text("We only ask for personal information when we truly need it to provide a service to you. We collect it by fair and lawful means, with your knowledge and consent. We also let you know why we’re collecting it and how it will be used.")
                                  Text("We only retain collected information for as long as necessary to provide you with your requested service. What data we store, we’ll protect within commercially acceptable means to prevent loss and theft, as well as unauthorized access, disclosure, copying, use or modification.")
                                  Text("We don’t share any personally identifying information publicly or with third-parties, except when required to by law.")
                                  Text("Our app may link to external sites that are not operated by us. Please be aware that we have no control over the content and practices of these sites, and cannot accept responsibility or liability for their respective privacy policies.")
                                  Text("You are free to refuse our request for your personal information, with the understanding that we may be unable to provide you with some of your desired services.")
                                  Text("Your continued use of our app will be regarded as acceptance of our practices around privacy and personal information. If you have any questions about how we handle user data and personal information, feel free to contact us.")
                                  Text("This policy is effective as of 2 February 2023.")
                              }
                          }
                      }.padding()
        }
        .navigationBarTitle("Privacy Policy", displayMode: .inline)
    }
}

