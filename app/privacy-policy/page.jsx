import { SitePage } from '../SitePage';

export const metadata = {
  title: 'Privacy Policy · Chess Offline: Play 2 Player',
  description: 'Information collection, data retention and your rights in Chess Offline: Play 2 Player.',
};

const email = <a href="mailto:shenmareparas@gmail.com">shenmareparas@gmail.com</a>;

const sections = [
  { id:'collection', title:'Information Collection and Use', body:<>
    <p>Chess Offline runs the chess engine and calculates hints on your device. You can play without signing in or connecting to the internet. Saved positions, move history, settings, reward balances and trial expiry are stored locally. Our custom analytics events do not include your moves or board positions.</p>
    <p>Online features use Google services. Requests can include IP addresses, app and device information, timestamps and identifiers. Some records relate to individual installations or events, even when reports show totals.</p>
  </> },
  { id:'analytics', title:'Usage analytics and experiments', body:<>
    <p>When enabled, Google Analytics for Firebase processes app instance identifiers, device and app details, approximate location derived from IP, sessions, app interactions and purchase events. We measure game starts and finishes, undo and hint requests, reward outcomes, ad impressions, errors, estimated ad revenue and Pro offers and unlocks. We compare undo ad formats to understand how changes affect play and revenue.</p>
    <p>In Android build 19 and later with analytics support, usage analytics is off by default. Turn it on or off under Settings → General → Usage Analytics. Turning it off stops future app analytics collection and does not erase earlier records. Android beta build 18 with analytics enabled starts collection automatically and lacks that switch. Update to a version with the switch when available or stop using that build to avoid further use. Contact {email} for help.</p>
    <p>Firebase Remote Config can run independently of usage analytics. It uses installation identifiers, app version, device and language information to deliver settings such as ad timing and experiment percentages. The app stores a random group number on the device to keep the undo format consistent.</p>
  </> },
  { id:'services', title:'Ads, purchases and achievements', body:<>
    <p>Google AdMob may collect and share IP addresses, approximate location, advertising and device identifiers, ad interactions and diagnostics such as crash and performance data for ad delivery, measurement, analytics and fraud prevention. Personalisation depends on your choices and applicable restrictions. Use Settings → General → Ad Privacy Settings where available. The Usage Analytics switch does not control AdMob.</p>
    <p>Google Play handles payment and may process purchase history. The app checks product IDs, purchase status and transaction records to unlock or restore Pro and recognise refunds. We do not receive your card details. Pro removes in-game ads. It does not change your analytics preference.</p>
    <p>On Android, Google Play Games may sign you in automatically according to your Play Games settings. Google uses your player identifier and achievement activity to sync achievements. Manage sign-in in Google Play Games.</p>
  </> },
  { id:'cookies', title:'Cookies and tracking technologies', body:
    <p>The Application or its third-party SDKs may use cookies, SDKs, pixels, and similar technologies to support functionality, analytics, or service delivery. Where required by applicable law, the Service Provider will obtain consent before using non-essential tracking technologies.</p>
  },
  { id:'rights', title:'Your Rights', body:
    <p>You may request access to, correction of, or deletion of your personal data held by the Service Provider. To exercise these rights, or to withdraw consent where processing is based on consent, contact the Service Provider at {email}.</p>
  },
  { id:'california', title:'Your California privacy rights (CCPA/CPRA)', body:<>
    <p>If you are a California resident, you have the right to know what personal information is collected, the right to delete personal information, the right to opt out of the sale or sharing of personal information, and the right to non-discrimination for exercising these rights. To exercise your CCPA/CPRA rights, contact the Service Provider at {email}.</p>
  </> },
  { id:'third-party-access', title:'Third Party Access', body: <p>Google processes data for the services described above. Records may relate to individual devices, installations or signed-in accounts. See <a href="https://firebase.google.com/support/privacy">Firebase privacy and security</a> and <a href="https://policies.google.com/privacy">Google’s Privacy Policy</a>.</p>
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
    <p>Local records remain until replaced, cleared or removed with the app. Google services have their own retention settings and policies. For example, see <a href="https://support.google.com/analytics/answer/7667196">Analytics retention</a>. The following periods apply to records held directly by the Service Provider:</p>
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
    <p>This privacy policy is effective as of 2026-12-31</p>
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
  return <SitePage title="Privacy Policy" subtitle={<time dateTime="2026-12-31">Effective December 31, 2026</time>}
    intro={'This privacy policy applies to the Chess Offline: Play 2 Player app for mobile devices, together with any related services operated by Paras Shenmare (collectively, the "Application"). Paras Shenmare is hereby referred to as the "Service Provider".'}
    sections={sections}/>;
}
