import { SitePage } from '../SitePage';

export const metadata = {
  title: 'Privacy Policy · Chess Offline: Play 2 Player',
  description: 'Information collection, data retention and your rights in Chess Offline: Play 2 Player.',
};

const email = <a href="mailto:shenmareparas@gmail.com">shenmareparas@gmail.com</a>;

const sections = [
  { id:'collection', title:'Information Collection and Use', body:<>
    <p>The Application collects information when you download and use it. This information may include information such as</p>
    <ul>
      <li>Your device's Internet Protocol address</li>
      <li>The pages of the Application that you visit, the time and date of your visit, the time spent on those pages</li>
      <li>The time spent on the Application</li>
      <li>your mobile operating system you use</li>
    </ul>
  </> },
  { id:'cookies', title:'Cookies and tracking technologies', body:
    <p>The Application or its third-party SDKs may use cookies, SDKs, pixels, and similar technologies to support functionality, analytics, or service delivery. Where required by applicable law, the Service Provider will obtain consent before using non-essential tracking technologies.</p>
  },
  { id:'rights', title:'Your Rights', body:
    <p>You may request access to, correction of, or deletion of your personal data held by the Service Provider. To exercise these rights, or to withdraw consent where processing is based on consent, contact the Service Provider at {email}.</p>
  },
  { id:'california', title:'Your California privacy rights (CCPA/CPRA)', body:<>
    <p>If you are a California resident, you have the right to know what personal information is collected, the right to delete personal information, the right to opt out of the sale or sharing of personal information, and the right to non-discrimination for exercising these rights. To exercise your CCPA/CPRA rights, contact the Service Provider at {email}.</p>
    <p>The Service Provider may use the information you provide to send important information, required notices, and, where permitted by law, marketing communications.</p>
    <p>For a better experience while using the Application, the Service Provider may require you to provide certain personally identifiable information, including but not limited to Google Play Game Services. The information the Service Provider requests will be retained and used as described in this privacy policy.</p>
  </> },
  { id:'third-party-access', title:'Third Party Access', body:
    <p>Only aggregated, anonymized data is periodically transmitted to external services to aid the Service Provider in improving the Application and their service. The Service Provider may share your information with third parties in the ways that are described in this privacy statement.</p>
  },
  { id:'transfers', title:'International Data Transfers', body:<>
    <p>The Service Provider or its third-party service providers may transfer personal data to countries outside your country of residence, including outside the European Economic Area (EEA). Where applicable law requires safeguards for international transfers, the Service Provider will use appropriate mechanisms.</p>
    <ul>
      <li>Standard Contractual Clauses (SCCs) approved by the European Commission</li>
      <li>Adequacy decisions or other legally recognized transfer mechanisms</li>
      <li>Your consent, where required and legally permitted</li>
    </ul>
    <p>Data protection laws in other countries may differ from those in your jurisdiction. Where required by law, the Service Provider will apply appropriate safeguards and obtain any consent required for the transfer.</p>
    <p>Please note that the Application utilizes third-party services that have their own Privacy Policy about handling data. Below are the links to the Privacy Policy of the third-party service providers used by the Application:</p>
    <ul>
      <li><a href="https://policies.google.com/privacy">Google Play Services</a></li>
      <li><a href="https://support.google.com/admob/answer/6128543">AdMob</a></li>
    </ul>
    <p>The Service Provider may disclose User Provided and Automatically Collected Information:</p>
    <ul>
      <li>as required by law, such as to comply with a subpoena, or similar legal process;</li>
      <li>when they believe in good faith that disclosure is necessary to protect their rights, protect your safety or the safety of others, investigate fraud, or respond to a government request;</li>
      <li>with their trusted services providers who work on their behalf, do not have an independent use of the information the Service Provider discloses to them, and have agreed to adhere to the rules set forth in this privacy statement.</li>
    </ul>
  </> },
  { id:'opt-out', title:'Opt-Out Rights', body:<>
    <p>You can stop further collection of information from your mobile device by uninstalling the Application. Uninstalling will stop the Application from collecting data from your device, but it does not automatically delete information that has already been transmitted to the Service Provider or to third parties.</p>
    <p>To request deletion of your personal data, to withdraw consent, or to exercise any of your rights, contact the Service Provider at {email}.</p>
  </> },
  { id:'retention', title:'Data Retention Policy', body:<>
    <p>The Service Provider retains personal data based on its necessity for the stated purposes:</p>
    <ul>
      <li>User Provided Data: Retained for the duration of your use of the Application plus 12 months thereafter, unless longer retention is required by law</li>
      <li>Automatically Collected Data: Retained for up to 24 months from collection, unless longer retention is required for legal compliance</li>
      <li>Aggregated and Anonymized Data: Retained indefinitely as it no longer identifies you</li>
      <li>Data required for legal compliance: Retained as long as required by applicable law</li>
    </ul>
    <p>You may request deletion of your personal data, subject to any legal obligation to retain it. If you want the Service Provider to delete User Provided Data submitted through the Application, please contact them at {email}. Please note that some User Provided Data may be required for the Application to function properly.</p>
  </> },
  { id:'children', title:'Children', body:<>
    <p>The Application is not intended for children under 16 years of age, or such higher age as required by applicable law. The Service Provider does not knowingly solicit data from children or market the Application to them.</p>
    <p>Where parental or guardian consent is required under applicable law, the Application is not intended for use without that consent. The Service Provider does not knowingly collect personally identifiable information from children under 16 years of age in violation of applicable law. In the event the Service Provider discovers that a child has provided personal information, the Service Provider will immediately delete this from their servers. If you are a parent or guardian and you are aware that your child has provided the Service Provider with personal information, please contact the Service Provider ({email}) so that they will be able to take the necessary actions.</p>
  </> },
  { id:'security', title:'Security', body:
    <p>The Service Provider is concerned about safeguarding the confidentiality of your information. The Service Provider provides physical, electronic, and procedural safeguards to protect information the Service Provider processes and maintains.</p>
  },
  { id:'breach', title:'Data Breach Notification', body:
    <p>If a data breach occurs that affects your personal data, the Service Provider will notify you in accordance with applicable legal requirements, including, where required, providing information about the nature of the breach and the steps being taken to address it.</p>
  },
  { id:'changes', title:'Changes', body:<>
    <p>The Service Provider may update this Privacy Policy from time to time. The Service Provider will notify you of material changes by posting the updated Privacy Policy with an effective date. Where required by law, the Service Provider will seek your consent to material changes before they take effect.</p>
    <p>Previous versions of this Privacy Policy will be maintained and made available upon request by contacting the Service Provider at {email}.</p>
    <p>This privacy policy is effective as of 2026-07-18</p>
  </> },
  { id:'consent', title:'Your Consent', body:
    <p>Where processing is based on consent, you provide that consent by affirmatively opting in to the relevant feature or action. You may withdraw consent at any time without affecting processing carried out before withdrawal. Processing based on other lawful bases is carried out as described above.</p>
  },
  { id:'contact', title:'Contact Us', body:<>
    <p>If you have any questions regarding privacy while using the Application, or have questions about the practices, please contact the Service Provider via email at {email}.</p>
    <p>This privacy policy page was generated by <a href="https://app-privacy-policy-generator.nisrulz.com/">App Privacy Policy Generator</a></p>
  </> },
];

export default function Privacy() {
  return <SitePage title="Privacy Policy" subtitle={<time dateTime="2026-07-18">Effective July 18, 2026</time>}
    intro={'This privacy policy applies to the Chess Offline: Play 2 Player app for mobile devices, together with any related services operated by Paras Shenmare (collectively, the "Application"). Paras Shenmare is hereby referred to as the "Service Provider".'}
    sections={sections}/>;
}
