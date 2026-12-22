import { Head } from '@inertiajs/react'
import { version as react_version } from 'react'

import SessionMenuItem from '~/components/SessionMenuItem'
import { useTranslation } from '~/lib/i18n'

import railsSvg from '/assets/rails.svg'
import inertiaSvg from '/assets/inertia.svg'
import reactSvg from '/assets/react.svg'

import cs from './index.module.css'

export default function InertiaExample(
  { rails_version, ruby_version, rack_version, inertia_rails_version }:
  { rails_version: string, ruby_version: string, rack_version: string, inertia_rails_version: string }
) {
  const { t } = useTranslation()
  const editInstruction = t('demoEditInstruction', { file: '{file}', hmr: '{hmr}' })

  return (
    <div className={cs.root}>
      <Head title={t('demoPageTitle')} />

      <nav aria-label={t('demoAccountNavigation')}>
        <SessionMenuItem />
      </nav>
      <nav className={cs.subNav}>
        <a href="https://rubyonrails.org" target="_blank">
          <img className={`${cs.logo} ${cs.rails}`} alt={t('demoRailsLogo')} src={railsSvg} />
        </a>
        <a href="https://inertia-rails.dev" target="_blank">
          <img className={`${cs.logo} ${cs.inertia}`} src={inertiaSvg} alt={t('demoInertiaLogo')} />
        </a>
        <a href="https://react.dev" target="_blank">
          <img
            className={`${cs.logo} ${cs.react}`}
            src={reactSvg}
            alt={t('demoReactLogo')}
          />
        </a>
      </nav>

      <div className={cs.footer}>
        <div className={cs.card}>
          <p>
            {editInstruction.split(/(\{file\}|\{hmr\})/).map((part) => {
              if (part === '{file}') return <code key={part}>app/frontend/pages/inertia_example/index.tsx</code>
              if (part === '{hmr}') return <abbr key={part} title={t('demoHmrTitle')}>HMR</abbr>
              return part
            })}
          </p>
        </div>

        <ul>
          <li>
            <ul>
              <li><strong>{t('demoRailsVersion')}</strong> {rails_version}</li>
              <li><strong>{t('demoRackVersion')}</strong> {rack_version}</li>
            </ul>
          </li>
          <li><strong>{t('demoRubyVersion')}</strong> {ruby_version}</li>
          <li>
            <ul>
              <li><strong>{t('demoInertiaRailsVersion')}</strong> {inertia_rails_version}</li>
              <li><strong>{t('demoReactVersion')}</strong> {react_version}</li>
            </ul>
          </li>
          </ul>
      </div>
    </div>
  )
}
